/* 何もしない libudev.so.1。Vivado に LD_PRELOAD で読ませる。
 *
 * Vivado 2025.2 は route_design のあと WebTalk のためにホストの情報を集め、
 * libXil_lmgr11.so が dlopen した libudev で udev_enumerate_scan_devices を
 * 呼ぶ。Docker Desktop (Apple Silicon、Rosetta) のコンテナでは、ここで
 * realloc(): invalid pointer で落ちる (build/vivado/hs_err_pid*.log)。
 * udev_new が NULL を返せば、デバイスの列挙は行われない。
 * 使われている関数は libXil_lmgr11.so の strings で調べた 20 個。
 */
#define STUB(name) void *name(void) { return 0; }

STUB(udev_new)
STUB(udev_unref)
STUB(udev_enumerate_new)
STUB(udev_enumerate_unref)
STUB(udev_enumerate_get_list_entry)
STUB(udev_list_entry_get_name)
STUB(udev_list_entry_get_next)
STUB(udev_list_entry_get_value)
STUB(udev_device_new_from_syspath)
STUB(udev_device_unref)
STUB(udev_device_get_devlinks_list_entry)
STUB(udev_device_get_devnode)
STUB(udev_device_get_devpath)
STUB(udev_device_get_devtype)
STUB(udev_device_get_properties_list_entry)
STUB(udev_device_get_subsystem)
STUB(udev_device_get_sysname)
STUB(udev_device_get_sysnum)
STUB(udev_device_get_syspath)

/* 0 を返すと「成功」になるので、失敗 (-1) を返す */
int udev_enumerate_scan_devices(void *e) { (void)e; return -1; }
