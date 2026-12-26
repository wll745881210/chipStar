// Taking the address of a specialization in an RDC build makes Clang put
// it in __clang_gpu_used_external. HipDynMem must be able to replace the
// signature and the driver must see a kernel with a local memory argument.
#include <hip/hip_runtime.h>
#include <cstdio>

template <class T> __global__ void fill(T *Out, T Value) {
  extern __shared__ int Scratch[];
  Scratch[threadIdx.x] = Value + threadIdx.x;
  __syncthreads();
  Out[threadIdx.x] = Scratch[1 - threadIdx.x];
}

template <class F, class... Args>
hipError_t launch(const F &Kernel, Args... Values) {
  void *Params[] = {&Values...};
  return hipLaunchKernel(reinterpret_cast<const void *>(Kernel), dim3(1),
                         dim3(2), Params, 2 * sizeof(int), nullptr);
}

int main() {
  int *Out;
  int Host[2] = {};
  if (hipMalloc(&Out, sizeof(Host)) != hipSuccess ||
      launch(fill<int>, Out, 41) != hipSuccess ||
      hipMemcpy(Host, Out, sizeof(Host), hipMemcpyDeviceToHost) != hipSuccess ||
      hipFree(Out) != hipSuccess || Host[0] != 42 || Host[1] != 41)
    return 1;
  std::puts("PASSED");
}
