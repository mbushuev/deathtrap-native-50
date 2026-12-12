// The retail hardware path submits one D3DTLVERTEX fan per face. For solid
// E3 faces, the palette and lighting are already baked into each vertex and
// the native callback leaves the same untextured render state for both flags.
bool IsE3SolidTriangle(const void* command) {
  uint32_t header[2];
  std::memcpy(header, command, sizeof(header));
  return (header[0] == 2 || header[0] == 4) && header[1] == 3;
}

struct E3Vertex {
  float x, y, z, rhw;
  uint32_t diffuse, specular;
  float u, v;
};
static_assert(sizeof(E3Vertex) == 32);

struct E3TriangleBatch {
  struct Range { uintptr_t begin, end; };
  std::array<Range, 64> ranges{};
  size_t range_count = 0;
  bool collect = false;

  void Record(uintptr_t begin, uintptr_t end) {
    if (!begin || end <= begin) return;
    if (range_count && ranges[range_count-1].end == begin)
      ranges[range_count-1].end = end;
    else if (range_count < ranges.size())
      ranges[range_count++] = {begin, end};
  }
  bool Contains(const void* command) const {
    const auto address = reinterpret_cast<uintptr_t>(command);
    for (size_t i = 0; i < range_count; ++i)
      if (address >= ranges[i].begin && address < ranges[i].end) return true;
    return false;
  }

  using Draw = HRESULT (STDMETHODCALLTYPE*)(void*, DWORD, DWORD, void*, DWORD, DWORD);
  static constexpr DWORD kList = 4, kFan = 6, kTL = 3, kNoLight = 4;
  std::array<E3Vertex, 3 * 64> vertices{};
  DWORD count = 0;
  float nearest = 0;
  void* device = nullptr;
  Draw draw = nullptr;

  void Flush() {
    if (!count) return;
    const DWORD n = count;
    count = 0;
    nearest = 0;
    if (n == 3 || FAILED(draw(device, kList, kTL, vertices.data(), n, kNoLight))) {
      for (DWORD i = 0; i < n; i += 3)
        draw(device, kFan, kTL, vertices.data()+i, 3, kNoLight);
    }
  }

  HRESULT Submit(Draw submit, void* target, DWORD primitive, DWORD type,
                 void* input, DWORD n, DWORD flags) {
    if (collect && primitive == kFan && type == kTL && n == 3 && flags == kNoLight && input) {
      E3Vertex triangle[3];
      std::memcpy(triangle, input, sizeof(triangle));
      float low = 1.f, high = 0;
      for (const auto& v : triangle) {
        if (!(v.rhw > 0 && v.rhw <= 1.f / 32.f)) {
          Flush();
          return submit(target, primitive, type, input, n, flags);
        }
        low = std::min(low, v.rhw);
        high = std::max(high, v.rhw);
      }
      // dxwrapper tests colour with 1.02 * RHW, then writes exact depth.
      // Delay depth writes only if every new fragment would pass against
      // every earlier triangle. Keep a margin for rasterizer rounding.
      if (target != device || draw != submit || count == vertices.size() ||
          low * 1.019f < nearest) Flush();
      device = target;
      draw = submit;
      nearest = std::max(nearest, high);
      std::memcpy(vertices.data()+count, triangle, sizeof(triangle));
      count += 3;
      return S_OK;
    }
    Flush();
    return submit(target, primitive, type, input, n, flags);
  }
};

thread_local E3TriangleBatch g_e3_batch;
RenderQueueCallback g_e3_polygon = nullptr;

E3CommandRange::E3CommandRange() : begin(
    g_e3_polygon && g_widescreen_world_render_active && HeroineE3VisualActive()
        ? *g_render_queue_next_cursor : 0) {}
E3CommandRange::~E3CommandRange() {
  if (begin) g_e3_batch.Record(begin, *g_render_queue_next_cursor);
}

HRESULT __stdcall SubmitE3Polygon(void* device, DWORD primitive, DWORD type,
                                 void* vertices, DWORD count, DWORD flags) {
  const auto table = *reinterpret_cast<uintptr_t**>(device);
  return g_e3_batch.Submit(reinterpret_cast<E3TriangleBatch::Draw>(table[0x74/4]),
                           device, primitive, type, vertices, count, flags);
}

__declspec(naked) void E3PolygonBridge() {
  __asm {
    pop eax
    push 6
    push edx
    push eax
    jmp SubmitE3Polygon
  }
}
