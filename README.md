# ClotVNC

[![Release](https://img.shields.io/github/v/release/e3-zi/ClotVNC?style=for-the-badge&color=red)](https://github.com/e3-zi/ClotVNC/releases/latest)
[![Release workflow](https://img.shields.io/github/actions/workflow/status/e3-zi/ClotVNC/release.yml?style=for-the-badge&label=build)](https://github.com/e3-zi/ClotVNC/actions/workflows/release.yml)

برنامه دسکتاپ (زبان Blood) برای پایش و کنترل اتصال‌های ورودی VNC روی سرویس `x11vnc.service`. نسخه‌ی پرتابل به‌صورت AppImage با لودر تشخیص محیط ارائه می‌شود.

نگهدارنده: [e3-zi](https://github.com/e3-zi)

## دانلود

آخرین نسخه از صفحه‌ی Releases قابل دانلود است:

**https://github.com/e3-zi/ClotVNC/releases/latest**

نام فایل خروجی نسخه‌دار: `ClotVNC-<version>-x86_64.AppImage` (همراه با `ClotVNC-<version>-x86_64.AppImage.sha256`)

```bash
chmod +x ClotVNC-0.4.1-x86_64.AppImage
./ClotVNC-0.4.1-x86_64.AppImage
```

## قابلیت‌ها

- رابط کاربری تمام‌مشکی (Always Black) با پالت سیاه/قرمز/سفید و بخش‌های شماره‌گذاری‌شده `[01]` تا `[09]`
- لوگوی `logo.webp` در هدر برنامه و به‌عنوان آیکون AppImage/دسکتاپ
- نوار ناوبری بالا با آیکون‌های سفارشی: `MONITORING` (اسکوپ، اتصال‌ها، ضبط‌کننده)، `HISTORY` (تاریخچه)، `ACL` (بلاک/وایت‌لیست و کنترل دسترسی)، `SETTINGS` (پورت، رمز، سرویس)
- ذخیره‌ی خودکار تب فعال در `~/.config/clotvnc/ui.conf` و بازیابی آن در اجرای بعدی
- نمایش اتصال‌های فعال (IP و پورت کلاینت) از روی سوکت‌های TCP پورت VNC
- تاریخچه اتصال‌ها با اولویت `/var/log/syslog`، سپس `/var/log/messages` و در نهایت `journalctl` (اتصال، قطع، مدت اتصال، احراز هویت ناموفق)
- تشخیص خودکار سرویس `x11vnc`: ابتدا `systemctl --user` و در صورت نبود/غیرفعال بودن، سرویس سیستمی `systemctl`
- بلاک/آنبلاک IP در بخش `[04] BLACKLIST` (ذخیره در `~/.config/clotvnc/blocked.txt`؛ IP بلاک‌شده در هر به‌روزرسانی خودکار قطع می‌شود)
- وایت‌لیست IP در بخش `[05] WHITELIST` (ذخیره در `~/.config/clotvnc/whitelist.txt`)؛ افزودن یک IP به هر لیست آن را از لیست دیگر حذف می‌کند
- حالت وایت‌لیست در بخش `[06] ACCESS CONTROL` (ذخیره در `~/.config/clotvnc/whitelist_mode.txt`)؛ وقتی روشن است، هر کلاینت زنده‌ای که در وایت‌لیست نباشد در هر پول قطع می‌شود
- دکمه Revoke برای حذف از وایت‌لیست و قطع فوری اتصال
- ضبط‌کننده مانیتور در بخش `[02] MONITOR RECORDER`: ثبت اتصال‌ها، قطع‌ها، احراز هویت ناموفق، بلاک/رد واتصال، و همه اقدامات (BLOCK/UNBLOCK/ALLOW/REVOKE/DISCONNECT/DENY/WL/PORT/PASS/RESTART) در `~/.config/clotvnc/events.log` (حداکثر ۲۴۰ رویداد، بدون تکرار)
- اسکوپ زنده در هدر: نمودار میلگرد ۶۲ رویداد آخر ضبط‌شده و نشانگر REC
- قطع اتصال دستی هر کلاینت (`x11vnc -R disconnect:<IP>`)
- سوئیچ «Deny new connections» (`x11vnc -R deny` / `nodeny`)
- تغییر رمز VNC (`x11vnc -storepasswd` + ری‌استارت سرویس)
- تغییر پورت VNC (ویرایش `-rfbport` در یونیت user یا system + `daemon-reload` + ری‌استارت)
- ری‌استارت سرویس و به‌روزرسانی خودکار هر ۲ ثانیه

## لودر (Launcher)

`packaging/clotvnc-loader` قبل از اجرای برنامه محیط را بررسی و منابع لازم را آماده می‌کند:

- تشخیص سیستم‌عامل/معماری (نیاز به `x86_64`)، نوع نشست و نمایشگر (`WAYLAND_DISPLAY` یا `DISPLAY`) و کشف خودکار `XAUTHORITY` (از جمله `/run/user/<uid>/gdm/Xauthority`)
- تنظیم `XDG_RUNTIME_DIR`، `LD_LIBRARY_PATH` برای `libwgpu_native.so` و `CLOTVNC_LOGO`
- بررسی کتابخانه Vulkan، ICDها و دستگاه GPU و بررسی سلامت کتابخانه‌های میزبان با `ldd`
- نصب فونت‌های همراه در `~/.local/share/fonts/clotvnc` و اجرای `fc-cache` در صورت تغییر
- مهاجرت خودکار وضعیت قدیمی از `~/.config/vncont` به `~/.config/clotvnc`
- بررسی وجود `x11vnc`، `systemctl`، `ss`، `journalctl`، وضعیت سرویس (user/system) و منبع تاریخچه
- ثبت گزارش در `~/.config/clotvnc/loader.log` و سپس `exec` باینری برنامه

## ساخت AppImage

پیش‌نیازها: باینری ساخته‌شده‌ی `ClotVNC`، فایل `~/.local/wgpu-prefix/lib/libwgpu_native.so` و `appimagetool`.

```bash
export PATH="$HOME/.blood/bin:$PATH"
export BLOOD_CC="$HOME/.local/wgpu-prefix/bin/wgpu-clang"
blood check
blood test
blood build clotvnc.main -o ClotVNC
./packaging/build-appimage.sh
```

خروجی: `dist/ClotVNC-x86_64.AppImage` شامل باینری، `libwgpu_native.so`، فونت‌ها، لوگو، آیکون، `.desktop` و لودر (`AppRun`).

## انتشار خودکار (GitHub Actions)

ورک‌فلو `.github/workflows/release.yml` روی رباط `ubuntu-22.04` (سازگار با glibc 2.35) این مراحل را انجام می‌دهد:

- نصب `clang-19`، `lld-19` و کتابخانه‌های توسعه‌ی Wayland/XCB/xkbcommon/FreeType/HarfBuzz/Fontconfig/DBus
- نصب کامپایلر Blood نسخه‌ی `0.0.27` و `wgpu-native` نسخه‌ی `v29.0.1.1`
- اجرای `blood check` و `blood test`، ساخت باینری و AppImage
- انتشار فایل `ClotVNC-<version>-x86_64.AppImage` و فایل `sha256` آن در GitHub Releases (به‌همراه آپلود به‌عنوان artifact ورک‌فلو)

روش‌های اجرا:

1. با push تگ نسخه (نسخه از نام تگ گرفته می‌شود):
   ```bash
   git tag v0.4.1
   git push origin v0.4.1
   ```
2. دستی از تب **Actions → Release → Run workflow** (ورودی `version` اختیاری است؛ خالی باشد از `version` فایل `package.blood` استفاده می‌شود).

اگر می‌خواهید Release با حساب `e3-zi` منتشر شود، Secret به نام `RELEASE_TOKEN` با یک Personal Access Token دارای دسترسی `contents: write` بسازید؛ در غیر این صورت از `GITHUB_TOKEN` استفاده می‌شود. نسخه‌ی برنامه در `package.blood` را قبل از تگ‌زدن به‌روز کنید.

## اجرا

```bash
./dist/ClotVNC-x86_64.AppImage
```

یا اجرای مستقیم لودر از مخزن:

```bash
DISPLAY=:0 XAUTHORITY=/run/user/1000/gdm/Xauthority XDG_RUNTIME_DIR=/run/user/1000 ./packaging/clotvnc-loader
```

## فایل‌های وضعیت

همه در `~/.config/clotvnc/` ساخته می‌شوند (در اولین اجرا از `~/.config/vncont` مهاجرت داده می‌شوند):

- `blocked.txt` — لیست سیاه (هر IP در یک خط)
- `whitelist.txt` — لیست سفید (هر IP در یک خط)
- `whitelist_mode.txt` — `1` یعنی حالت وایت‌لیست فعال است
- `events.log` — لاگ TSV رویدادهای ضبط‌شده (`time|kind|ip|detail|sig`)
- `ui.conf` — شماره تب فعال (0 تا 3)
- `loader.log` — گزارش آخرین اجرای لودر

## فونت‌ها

فونت‌ها در `assets/fonts/` هستند و لودر آن‌ها را در `~/.local/share/fonts/clotvnc` نصب می‌کند:

- `Unbounded` (Bold/Medium): عنوان برند
- `Chakra Petch` (Regular/Medium/SemiBold/Bold): متن رابط
- `JetBrains Mono` (Regular/Bold): IP، پورت و برچسب‌های داده

## نکات

- رمز VNC حداکثر ۸ کاراکتر کلاسیک؛ ورودی رمز در فیلد بدون ماسک نمایش داده می‌شود.
- تغییر پورت یا رمز، سرویس `x11vnc` را ری‌استارت می‌کند و اتصال‌های فعلی قطع می‌شوند.
- پورت مجاز: ۱۰۲۴ تا ۶۵۵۳۵.
