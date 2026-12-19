#include <CoreFoundation/CoreFoundation.h>
#ifdef DEBUG
#include <CoreFoundation/CFLogUtilities.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

int copyEntitlementDataFromFile(const char *path, CFMutableDataRef output);

enum {
	kCopyEntSuccess = 0,
	kCopyEntArgumentNull = 1,
	kCopyEntMapFail = 2,
	kCopyEntMachO = 3,
	kCopyEntUnknown = 4
};

#ifdef DEBUG
CFStringRef entErrorString(int code);
#endif

#ifdef __cplusplus
}
#endif
