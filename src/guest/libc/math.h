/* FF7Recomp: the part of <math.h> the lifted game uses (README) */
#pragma once
#define NAN       __builtin_nanf("")
#define INFINITY  __builtin_inff()
#define HUGE_VAL  __builtin_huge_val()
#define HUGE_VALF __builtin_huge_valf()
#define isnan(x)    __builtin_isnan(x)
#define isinf(x)    __builtin_isinf(x)
#define isfinite(x) __builtin_isfinite(x)
#define signbit(x)  __builtin_signbit(x)
double sqrt(double);   float sqrtf(float);
double fabs(double);   float fabsf(float);
double floor(double);  float floorf(float);
double ceil(double);   float ceilf(float);
double trunc(double);  float truncf(float);
double round(double);  float roundf(float);
double rint(double);   double nearbyint(double);
long   lrint(double);  long long llrint(double);
long   lround(double); long long llround(double);
double fmod(double, double);
double remainder(double, double);
double frexp(double, int *);
double ldexp(double, int);
double scalbn(double, int);
double modf(double, double *);
double sin(double);  double cos(double);  double tan(double);
double asin(double); double acos(double); double atan(double); double atan2(double, double);
double sinh(double); double cosh(double); double tanh(double);
double exp(double);  double exp2(double); double expm1(double);
double log(double);  double log2(double); double log10(double); double log1p(double);
double pow(double, double);
double hypot(double, double);
double copysign(double, double);
float  sinf(float); float cosf(float); float tanf(float); float atan2f(float, float);
float  powf(float, float); float expf(float); float logf(float);
