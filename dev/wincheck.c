// Return 0 if a visible on-screen window of the given owner (default
// "Mixxx Lite") exists and is larger than 200x100. Used by smoke-test.sh
// because Mixxx's own log lines can sit in the QFile buffer for a while.
//
// Build: clang dev/wincheck.c -framework ApplicationServices -o wincheck

#include <ApplicationServices/ApplicationServices.h>
#include <stdio.h>
#include <string.h>

int main(int argc, char **argv) {
    const char *want = argc > 1 ? argv[1] : "Mixxx Lite";
    CFArrayRef windows = CGWindowListCopyWindowInfo(
            kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements,
            kCGNullWindowID);
    if (!windows) {
        return 2;
    }
    int found = 0;
    CFIndex count = CFArrayGetCount(windows);
    for (CFIndex i = 0; i < count; ++i) {
        CFDictionaryRef info = CFArrayGetValueAtIndex(windows, i);
        CFStringRef owner = CFDictionaryGetValue(info, kCGWindowOwnerName);
        if (!owner) {
            continue;
        }
        char name[256];
        if (!CFStringGetCString(owner, name, sizeof(name), kCFStringEncodingUTF8)) {
            continue;
        }
        if (strcmp(name, want) != 0) {
            continue;
        }
        int width = 0;
        int height = 0;
        int windowNumber = 0;
        CFDictionaryRef bounds = CFDictionaryGetValue(info, kCGWindowBounds);
        if (bounds) {
            CFNumberRef num = CFDictionaryGetValue(bounds, CFSTR("Width"));
            if (num) {
                CFNumberGetValue(num, kCFNumberIntType, &width);
            }
            num = CFDictionaryGetValue(bounds, CFSTR("Height"));
            if (num) {
                CFNumberGetValue(num, kCFNumberIntType, &height);
            }
        }
        CFNumberRef number = CFDictionaryGetValue(info, kCGWindowNumber);
        if (number) {
            CFNumberGetValue(number, kCFNumberIntType, &windowNumber);
        }
        printf("window %s %dx%d id=%d\n", want, width, height, windowNumber);
        if (width > 200 && height > 100) {
            found = 1;
        }
    }
    CFRelease(windows);
    return found ? 0 : 1;
}
