#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <dbghelp.h>
#include <cstdio>
#include <cwchar>

static LONG WINAPI mc2CrashFilter(EXCEPTION_POINTERS* info)
{
    wchar_t path[128];
    SYSTEMTIME now;
    GetSystemTime(&now);
    swprintf_s(path, L"mc2-crash-%04u%02u%02u-%02u%02u%02u-%lu.dmp",
        now.wYear, now.wMonth, now.wDay, now.wHour, now.wMinute, now.wSecond,
        GetCurrentProcessId());
    HANDLE file = CreateFileW(path, GENERIC_WRITE, 0, nullptr, CREATE_NEW,
                              FILE_ATTRIBUTE_NORMAL, nullptr);
    if (file != INVALID_HANDLE_VALUE) {
        MINIDUMP_EXCEPTION_INFORMATION exceptionInfo = {};
        exceptionInfo.ThreadId = GetCurrentThreadId();
        exceptionInfo.ExceptionPointers = info;
        exceptionInfo.ClientPointers = FALSE;
        BOOL ok = MiniDumpWriteDump(GetCurrentProcess(), GetCurrentProcessId(),
            file, MiniDumpNormal, &exceptionInfo, nullptr, nullptr);
        CloseHandle(file);
        if (!ok) DeleteFileW(path);
    }
    return EXCEPTION_CONTINUE_SEARCH;
}

void mc2InstallDiagnostics()
{
    SetUnhandledExceptionFilter(mc2CrashFilter);
}

bool mc2ValidateStartupData()
{
    wchar_t exe[32768];
    DWORD length = GetModuleFileNameW(nullptr, exe, 32768);
    if (!length || length >= 32768) return false;
    const wchar_t* name = wcsrchr(exe, L'\\');
    if (_wcsicmp(name ? name + 1 : exe, L"mc2.exe") != 0) return true;
    const wchar_t* required[] = {L"system.cfg"};
    for (const auto* path : required) {
        WIN32_FILE_ATTRIBUTE_DATA data = {};
        if (!GetFileAttributesExW(path, GetFileExInfoStandard, &data) ||
            (data.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) ||
            (!data.nFileSizeHigh && !data.nFileSizeLow)) {
            fprintf(stderr, "[Startup] Missing or empty system.cfg in working directory\n");
            MessageBoxW(nullptr, L"Missing or empty system.cfg. Launch mc2.exe from a prepared copy of your game data directory, not the standalone download.",
                        L"MechCommander 2 startup", MB_OK | MB_ICONERROR);
            return false;
        }
    }
    return true;
}
