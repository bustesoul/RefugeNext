#include <winsock2.h>
#include <iphlpapi.h>
#include <tlhelp32.h>

#include "game_process.h"
#include "utils.h"

namespace {
using Value = flutter::EncodableValue;
using Map = flutter::EncodableMap;

bool IsGame(const wchar_t* name) {
  return _wcsicmp(name, L"StarCitizen.exe") == 0 ||
         _wcsicmp(name, L"StarCitizenDev.exe") == 0;
}

// A zero client port means discovery. With a client port, check the exact
// established loopback connection *before* handing its socket to gRPC.
bool FindOwner(int client_port, DWORD* owner) {
  const auto table_class = client_port ? TCP_TABLE_OWNER_PID_CONNECTIONS
                                      : TCP_TABLE_OWNER_PID_LISTENER;
  DWORD bytes = 0;
  if (GetExtendedTcpTable(nullptr, &bytes, FALSE, AF_INET, table_class, 0) !=
      ERROR_INSUFFICIENT_BUFFER) return false;
  std::vector<unsigned char> data(bytes);
  if (GetExtendedTcpTable(data.data(), &bytes, FALSE, AF_INET, table_class, 0)
      != NO_ERROR) return false;
  const auto* table = reinterpret_cast<const MIB_TCPTABLE_OWNER_PID*>(data.data());
  for (DWORD i = 0; i < table->dwNumEntries; ++i) {
    const auto& row = table->table[i];
    if (ntohs(static_cast<u_short>(row.dwLocalPort)) != 2942) continue;
    if (client_port) {
      if (row.dwState != MIB_TCP_STATE_ESTAB ||
          row.dwLocalAddr != htonl(INADDR_LOOPBACK) ||
          row.dwRemoteAddr != htonl(INADDR_LOOPBACK) ||
          ntohs(static_cast<u_short>(row.dwRemotePort)) != client_port) continue;
    } else if (row.dwLocalAddr != htonl(INADDR_LOOPBACK) &&
               row.dwLocalAddr != INADDR_ANY) {
      continue;
    }
    if (!row.dwOwningPid || (*owner && *owner != row.dwOwningPid)) return false;
    *owner = row.dwOwningPid;
  }
  return true;
}

Map Describe(DWORD pid, const wchar_t* name) {
  Map info = {{Value("pid"), Value(static_cast<int64_t>(pid))},
              {Value("name"), Value(Utf8FromUtf16(name))}};
  HANDLE process = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
  if (process) {
    DWORD size = 32768;
    std::vector<wchar_t> image(size);
    if (QueryFullProcessImageNameW(process, 0, image.data(), &size)) {
      info[Value("image")] = Value(Utf8FromUtf16(image.data()));
    }
    FILETIME birth, exit_time, kernel, user;
    if (GetProcessTimes(process, &birth, &exit_time, &kernel, &user)) {
      info[Value("birth")] = Value((static_cast<int64_t>(birth.dwHighDateTime)
                                   << 32) | birth.dwLowDateTime);
    }
    CloseHandle(process);
  }
  return info;
}
}  // namespace

void InspectGame(const flutter::MethodCall<Value>& call,
                 std::unique_ptr<flutter::MethodResult<Value>> result) {
  if (call.method_name() != "inspect") {
    result->NotImplemented();
    return;
  }
  const auto* port = std::get_if<int32_t>(call.arguments());
  DWORD owner = 0;
  if (!port || *port < 0 || *port > 65535 || !FindOwner(*port, &owner)) {
    result->Error("unverified");
    return;
  }
  HANDLE snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if (snapshot == INVALID_HANDLE_VALUE) {
    result->Error("unverified");
    return;
  }
  PROCESSENTRY32W entry{};
  entry.dwSize = sizeof(entry);
  Map info;
  for (BOOL more = Process32FirstW(snapshot, &entry); more;
       more = Process32NextW(snapshot, &entry)) {
    if (IsGame(entry.szExeFile) && (!owner || entry.th32ProcessID == owner)) {
      info = Describe(entry.th32ProcessID, entry.szExeFile);
      break;
    }
  }
  CloseHandle(snapshot);
  info[Value("listening")] = Value(owner != 0);
  result->Success(Value(info));
}
