// ff7_7z_size.c: how big a .7z mod unpacks to, read from its index alone (the LZMA SDK's 7z
// reader, as the core's un7z.c). ModDownloader fetches only the start and end of the download
// into a sparse file of the download's size, so this answers before the whole download.
#include <stdlib.h>
#include "7z.h"
#include "7zAlloc.h"
#include "7zCrc.h"
#include "7zFile.h"
#include "ff7_unzip.h"

static const ISzAlloc g_alloc = { SzAlloc, SzFree };
static const ISzAlloc g_alloc_temp = { SzAllocTemp, SzFreeTemp };

long long ff7_7z_unpacked_size(const char *archive) {
    static int crc_ready;
    if (!crc_ready) { CrcGenerateTable(); crc_ready = 1; }
    CFileInStream in;
    if (InFile_Open(&in.file, archive) != 0) return -1;
    FileInStream_CreateVTable(&in);
    CLookToRead2 look;
    LookToRead2_CreateVTable(&look, False);
    look.bufSize = 1 << 16;
    look.buf = (Byte *)malloc(look.bufSize);
    look.realStream = &in.vt;
    LookToRead2_INIT(&look);
    CSzArEx db;
    SzArEx_Init(&db);
    long long total = -1;
    if (look.buf && SzArEx_Open(&db, &look.vt, &g_alloc, &g_alloc_temp) == SZ_OK) {
        UInt64 t = 0;
        for (UInt32 f = 0; f < db.db.NumFolders; f++) t += SzAr_GetFolderUnpackSize(&db.db, f);
        total = (long long)t;
    }
    SzArEx_Free(&db, &g_alloc);
    free(look.buf);
    File_Close(&in.file);
    return total;
}
