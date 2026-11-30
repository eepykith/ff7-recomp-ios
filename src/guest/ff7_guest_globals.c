/* The state the lifted game reads on every call and memory access, defined in the game's
 * own library (Frameworks/libff7_guest.dylib, built on the player's Mac by the Builder)
 * so that code reaches it directly. The engine is built without these definitions
 * (FF7_GUEST_DYLIB, tools/apply_metal_overlay.sh) and finds them here when the app loads.
 * Keep in step with pcrecomp's host_lite.c and the core's ff7_overrides.c. */
#include <stddef.h>
#include <stdint.h>

#define ICALL_TRACE_SIZE 128
#define TEXT_LO 0x00401000u
#define TEXT_HI 0x007B6000u

uint32_t  g_eax, g_ecx, g_edx, g_esp, g_ebx, g_esi, g_edi, g_ebp;
double    g_st[8];
int       g_fp_top;
uint16_t  g_fpu_cw = 0x027F;
uint16_t  g_seg_cs, g_seg_ds, g_seg_es, g_seg_fs, g_seg_gs, g_seg_ss;
uint64_t  g_mm[8];
uint32_t  g_fs_base, g_gs_base;
ptrdiff_t g_mem_base = 0;
uint32_t  g_cur_func;
const char *g_cur_import;
uint32_t  g_icall_trace[ICALL_TRACE_SIZE], g_icall_from[ICALL_TRACE_SIZE];
uint32_t  g_icall_trace_idx, g_icall_count;

/* pcrecomp's recomp_types.h defines these weakly in every file; here they are the one copy */
uint32_t  g_flag_k, g_flag_a, g_flag_b, g_flag_cf;
int64_t   g_st_i64[8];
uint32_t  g_cpuid_edx1 = 0xFFFFFFFFu, g_cpuid_ecx1 = 0xFFFFFFFFu;
uint32_t  g_cpuid_edx_ext = 0xFFFFFFFFu;
void    (*recomp_yield_hook)(void);
uint32_t  g_backedges;

uint32_t ff7_override_bits[(TEXT_HI - TEXT_LO + 31u) / 32u];
uint32_t ff7_callsite_bits[(TEXT_HI - TEXT_LO + 31u) / 32u];
uint32_t ff7_callsite_cur;
