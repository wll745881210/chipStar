// A packed subobject has no implicit tail padding. Counting that padding
// would make clSetKernelArg pass 24 bytes for this 16-byte argument.
#include <hip/hip_runtime.h>
#include <cstdio>

struct __attribute__((packed)) Inner {
  unsigned long long X;
  unsigned char Y;
};

struct Outer {
  Inner Value;
  unsigned char Tail[7];
};

static_assert(sizeof(Outer) == 16, "Unexpected host layout");

__global__ void readPacked(Outer Arg, unsigned *Out) {
  *Out = Arg.Value.X + Arg.Value.Y + Arg.Tail[6];
}

int main() {
  unsigned *Out;
  unsigned Result = 0;
  if (hipMalloc(&Out, sizeof(Result)) != hipSuccess)
    return 1;
  Outer Arg = {{17, 23}, {0, 0, 0, 0, 0, 0, 2}};
  readPacked<<<1, 1>>>(Arg, Out);
  if (hipGetLastError() != hipSuccess ||
      hipMemcpy(&Result, Out, sizeof(Result), hipMemcpyDeviceToHost) !=
          hipSuccess ||
      hipFree(Out) != hipSuccess || Result != 42) {
    std::puts("FAIL");
    return 1;
  }
  std::puts("PASS");
}
