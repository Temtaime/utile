#pragma attribute(push, nothrow)

#define EXPORT_END(x) const typeof(x) _d_##x = x;
#define EXPORT_BEGIN(x) const typeof(_d_##x) x = _d_##x;
