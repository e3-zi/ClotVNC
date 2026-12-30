<p align="center">
  <img src="assets/clotvnc.png" width="128" height="128" alt="ClotVNC logo">
</p>

<h1 align="center">ClotVNC</h1>
<p align="center"><strong>VNC Access Sentinel</strong> — monitor and control incoming <code>x11vnc</code> connections.</p>

<p align="center">
  <a href="https://github.com/e3-zi/ClotVNC/releases/latest"><img src="https://img.shields.io/github/v/release/e3-zi/ClotVNC?style=for-the-badge&label=download&color=red" alt="Latest release"></a>
  <a href="https://github.com/e3-zi/ClotVNC/actions/workflows/release.yml"><img src="https://img.shields.io/github/actions/workflow/status/e3-zi/ClotVNC/release.yml?style=for-the-badge&label=build" alt="Build status"></a>
</p>

ClotVNC is a native Linux desktop app written in [Blood](https://github.com/anomalyco/blood) for watching and controlling incoming VNC sessions served by `x11vnc`. It has an **Always Black** interface with a black, red, and white palette, live connection monitoring, connection history, IP access control, a monitor recorder, and direct service settings.

Maintained by [e3-zi](https://github.com/e3-zi).

## Screenshots

**Monitoring** — live connections, event scope, and monitor recorder.

![ClotVNC monitoring screen](assets/screenshots/monitoring.png)

**Settings** — VNC port, VNC password, and x11vnc service control.

![ClotVNC settings screen](assets/screenshots/settings.png)

## Features

- **Always Black UI** — black/red/white neo-brutalist design with numbered sections `[01]` through `[09]`.
- **Custom logo and branding** — `logo.webp` is used in the app header and as the AppImage/desktop icon.
- **Live connections** — shows active VNC peers (IP and client port) from the VNC port's TCP sockets.
- **Monitor recorder** — records connections, disconnects, failed authentication, blocks/denies, and every action with real timestamps; includes a 62-event scope graph and `REC` indicator.
- **Connection history** — shows connect/disconnect/session duration/auth-failure events. Reads `/var/log/syslog`, then `/var/log/messages`, with `journalctl` as fallback.
- **Access control** — blacklist, whitelist, and whitelist-only mode. Blocked peers are disconnected on every poll; whitelist mode disconnects any live peer not on the whitelist.
- **Manual controls** — disconnect a client, toggle “Deny new connections”, revoke an allowed IP, change the VNC password and port, and restart the service.
- **Service detection** — prefers the active/existing `systemctl --user` unit and automatically falls back to the system `systemctl` unit.
- **Portable AppImage** — bundles the app, `libwgpu_native.so`, fonts, logo, desktop entry, and a startup loader that checks the host environment.
- **Remembers the active tab** across restarts in `~/.config/clotvnc/ui.conf`.

## Download and Run

Download the latest AppImage from [GitHub Releases](https://github.com/e3-zi/ClotVNC/releases/latest):

```bash
chmod +x ClotVNC-0.4.1-x86_64.AppImage
./ClotVNC-0.4.1-x86_64.AppImage
```

The release includes `ClotVNC-<version>-x86_64.AppImage.sha256`.

Run as your normal desktop user for a user `x11vnc` service. Use `sudo` only when you need to manage a system-wide unit; with `sudo`, settings and logs live under `/root/.config/clotvnc`.

### Requirements

- Linux x86_64 with X11 or Wayland and a Vulkan-capable GPU/driver.
- glibc 2.34+ (built on Ubuntu 22.04; tested on Ubuntu 22.04 with glibc 2.35).
- `x11vnc` with a systemd user or system service, plus `systemctl` and `ss` for full functionality.
- `rsyslog`/syslog or `journald` for connection history.

The bundled loader checks the OS, display/session, GPU/Vulkan, host libraries, `x11vnc`, `systemctl`, `ss`, and history source, installs the bundled fonts, then launches ClotVNC. Its log is written to `~/.config/clotvnc/loader.log`.

## How to Use

The top navigation has four tabs:

### `MONITORING`

- `[01] ACTIVE CONNECTIONS` lists live TCP peers connected to the VNC port. Each peer can be disconnected manually.
- `[02] MONITOR RECORDER` lists timestamped events and actions. The header scope shows the latest 62 recorded events; `REC` indicates recording is active.
- Use the **Deny new connections** control to run `x11vnc -R deny` / `nodeny`.
- **REFRESH** triggers an immediate poll; polling otherwise runs every 2 seconds.

### `HISTORY`

Shows connection, disconnect, session duration, and failed-authentication events from the best available local log source: `/var/log/syslog` → `/var/log/messages` → `journalctl`. The active source is displayed in the UI.

### `ACL`

- `[04] BLACKLIST` — add or remove blocked IPs. A blocked IP is disconnected on every poll and saved to `blocked.txt`.
- `[05] WHITELIST` — add or remove allowed IPs. `REVOKE` removes an IP and immediately disconnects that peer.
- `[06] ACCESS CONTROL` — enable whitelist-only mode. Any live peer not in the whitelist is disconnected on every poll. Adding an IP to one list removes it from the other.

### `SETTINGS`

- `[07] VNC PORT` — change the port in the user/system `x11vnc` unit, run `daemon-reload`, and restart the service. Range: `1024–65535`.
- `[08] VNC PASSWORD` — run `x11vnc -storepasswd` and restart the service.
- `[09] SERVICE` — shows the detected unit scope and restarts `x11vnc`.

## State Files

Stored under `~/.config/clotvnc/`:

- `blocked.txt` — blacklisted IPs, one per line.
- `whitelist.txt` — whitelisted IPs, one per line.
- `whitelist_mode.txt` — `1` when whitelist-only mode is enabled.
- `events.log` — recorder log (TSV, up to 240 events, deduplicated).
- `ui.conf` — last active tab (`0`–`3`).
- `loader.log` — startup loader report.

Legacy state from `~/.config/vncont` is migrated automatically on first run.

## Notes

- VNC passwords are limited to 8 characters; the password field is plain text and clears after success.
- Changing the port, password, or restarting the service drops live VNC clients.
- The bundled fonts are `Unbounded`, `Chakra Petch`, and `JetBrains Mono`. The loader installs them to `~/.local/share/fonts/clotvnc`.

## Development

```bash
export PATH="$HOME/.blood/bin:$PATH"
export BLOOD_CC="$HOME/.local/wgpu-prefix/bin/wgpu-clang"
blood check
blood test
blood build clotvnc.main -o ClotVNC
./packaging/build-appimage.sh
```

Releases are built and published automatically by `.github/workflows/release.yml` when a `v*` tag is pushed.

---

<h1 dir="rtl" align="right">ClotVNC</h1>

<p dir="rtl" align="right">
  <img src="assets/clotvnc.png" width="96" height="96" alt="لوگوی ClotVNC" align="right">
  <strong>VNC Access Sentinel</strong> — برنامه‌ی دسکتاپ لینوکس برای پایش و کنترل اتصال‌های ورودی <code>x11vnc</code>.
</p>

<p dir="rtl" align="right">
  <a href="https://github.com/e3-zi/ClotVNC/releases/latest"><img src="https://img.shields.io/github/v/release/e3-zi/ClotVNC?style=for-the-badge&label=download&color=red" alt="آخرین نسخه"></a>
  <a href="https://github.com/e3-zi/ClotVNC/actions/workflows/release.yml"><img src="https://img.shields.io/github/actions/workflow/status/e3-zi/ClotVNC/release.yml?style=for-the-badge&label=build" alt="وضعیت ساخت"></a>
</p>

<div dir="rtl" align="right">

ClotVNC یک برنامه‌ی دسکتاپ لینوکس با زبان [Blood](https://github.com/anomalyco/blood) است که برای دیدن و کنترل اتصال‌های ورودی VNC روی سرویس `x11vnc` ساخته شده. رابط کاربری آن **Always Black** با پالت سیاه/قرمز/سفید است و مانیتورینگ زنده‌ی اتصال‌ها، تاریخچه‌ی اتصال، کنترل دسترسی IP، ضبط‌کننده‌ی رویدادها و تنظیمات مستقیم سرویس را دارد.

نگهدارنده: [e3-zi](https://github.com/e3-zi)

## تصاویر

دو اسکرین‌شات بالا (بخش **Screenshots**) نمای **Monitoring** و **Settings** برنامه را نشان می‌دهند:

- `assets/screenshots/monitoring.png` — اتصال‌های فعال، اسکوپ رویدادها و ضبط‌کننده
- `assets/screenshots/settings.png` — پورت VNC، رمز VNC و کنترل سرویس `x11vnc`

## امکانات

- **رابط تمام‌مشکی** با طراحی سیاه/قرمز/سفید و بخش‌های شماره‌گذاری‌شده `[01]` تا `[09]`
- **لوگو و برندینگ اختصاصی**: `logo.webp` در هدر برنامه و به‌عنوان آیکون AppImage و دسکتاپ استفاده می‌شود
- **اتصال‌های زنده**: نمایش IP و پورت کلاینت‌های متصل از روی سوکت‌های TCP پورت VNC
- **ضبط‌کننده‌ی مانیتور**: ثبت اتصال، قطع، احراز هویت ناموفق، بلاک/رد و همه‌ی اقدامات با زمان واقعی، همراه نمودار ۶۲ رویداد آخر و نشانگر `REC`
- **تاریخچه‌ی اتصال**: نمایش اتصال/قطع/مدت اتصال/احراز هویت ناموفق؛ اول `/var/log/syslog`، سپس `/var/log/messages` و در نهایت `journalctl`
- **کنترل دسترسی**: بلاک‌لیست، وایت‌لیست و حالت فقط-وایت‌لیست؛ IP بلاک‌شده در هر پول قطع می‌شود و در حالت وایت‌لیست هر کلاینت خارج از لیست قطع می‌شود
- **کنترل دستی**: قطع اتصال کلاینت، روشن/خاموش کردن «Deny new connections»، حذف IP از وایت‌لیست با `REVOKE`، تغییر رمز و پورت VNC و ری‌استارت سرویس
- **تشخیص خودکار سرویس**: اولویت با یونیت فعال `systemctl --user` و در غیر این صورت یونیت سیستمی `systemctl`
- **AppImage پرتابل**: شامل برنامه، `libwgpu_native.so`، فونت‌ها، لوگو، فایل دسکتاپ و لودر بررسی محیط
- **ذخیره‌ی تب فعال** در `~/.config/clotvnc/ui.conf`

## دانلود و اجرا

آخرین نسخه را از [GitHub Releases](https://github.com/e3-zi/ClotVNC/releases/latest) دانلود کنید:

```bash
chmod +x ClotVNC-0.4.1-x86_64.AppImage
./ClotVNC-0.4.1-x86_64.AppImage
```

فایل checksum با نام `ClotVNC-<version>-x86_64.AppImage.sha256` هم در Release قرار دارد.

برنامه را با کاربر عادی دسکتاپ اجرا کنید؛ `sudo` فقط برای مدیریت یونیت سیستمی لازم است. در حالت `sudo`، تنظیمات و لاگ‌ها در `/root/.config/clotvnc` ذخیره می‌شوند.

### پیش‌نیازها

- لینوکس x86_64 با X11 یا Wayland و GPU/درایور دارای Vulkan
- glibc نسخه‌ی 2.34 یا بالاتر (ساخته‌شده روی Ubuntu 22.04؛ تست‌شده روی Ubuntu 22.04 با glibc 2.35)
- `x11vnc` همراه سرویس systemd (user یا system)، `systemctl` و `ss` برای امکانات کامل
- `rsyslog`/syslog یا `journald` برای تاریخچه‌ی اتصال

لودر همراه برنامه سیستم‌عامل، نشست/نمایشگر، GPU/Vulkan، کتابخانه‌های میزبان، `x11vnc`، `systemctl`، `ss` و منبع تاریخچه را بررسی می‌کند، فونت‌ها را نصب می‌کند و سپس ClotVNC را اجرا می‌کند. گزارش آن در `~/.config/clotvnc/loader.log` نوشته می‌شود.

## نحوه‌ی استفاده

نوار ناوبری بالا چهار تب دارد:

### `MONITORING`

- `[01] ACTIVE CONNECTIONS`: لیست کلاینت‌های زنده‌ی متصل به پورت VNC؛ هر کلاینت را می‌توان دستی قطع کرد.
- `[02] MONITOR RECORDER`: رویدادها و اقدامات با زمان؛ اسکوپ هدر ۶۲ رویداد آخر را نشان می‌دهد و `REC` یعنی ضبط فعال است.
- کنترل **Deny new connections** دستور `x11vnc -R deny` یا `nodeny` را اجرا می‌کند.
- دکمه‌ی **REFRESH** پول فوری می‌زند؛ در غیر این صورت هر ۲ ثانیه به‌روزرسانی انجام می‌شود.

### `HISTORY`

اتصال، قطع، مدت اتصال و احراز هویت ناموفق را از بهترین منبع موجود نشان می‌دهد: `/var/log/syslog` → `/var/log/messages` → `journalctl`. منبع فعال در رابط کاربری نمایش داده می‌شود.

### `ACL`

- `[04] BLACKLIST`: افزودن/حذف IPهای بلاک‌شده؛ IP بلاک‌شده در هر پول قطع می‌شود و در `blocked.txt` ذخیره می‌شود.
- `[05] WHITELIST`: افزودن/حذف IPهای مجاز؛ دکمه‌ی `REVOKE` IP را حذف و همان لحظه اتصالش را قطع می‌کند.
- `[06] ACCESS CONTROL`: فعال‌کردن حالت فقط-وایت‌لیست؛ هر کلاینت زنده‌ی خارج از وایت‌لیست در هر پول قطع می‌شود. افزودن IP به یک لیست آن را از لیست دیگر حذف می‌کند.

### `SETTINGS`

- `[07] VNC PORT`: تغییر پورت در یونیت user/system، اجرای `daemon-reload` و ری‌استارت سرویس. بازه‌ی مجاز: `1024–65535`.
- `[08] VNC PASSWORD`: اجرای `x11vnc -storepasswd` و ری‌استارت سرویس.
- `[09] SERVICE`: نمایش نوع یونیت تشخیص‌داده‌شده و ری‌استارت `x11vnc`.

## فایل‌های وضعیت

در `~/.config/clotvnc/` ذخیره می‌شوند:

- `blocked.txt` — IPهای بلاک‌شده (هر خط یک IP)
- `whitelist.txt` — IPهای وایت‌لیست (هر خط یک IP)
- `whitelist_mode.txt` — مقدار `1` یعنی حالت فقط-وایت‌لیست فعال است
- `events.log` — لاگ ضبط‌کننده (TSV، حداکثر ۲۴۰ رویداد، بدون تکرار)
- `ui.conf` — تب فعال قبلی (`0` تا `3`)
- `loader.log` — گزارش آخرین اجرای لودر

وضعیت قدیمی در `~/.config/vncont` در اولین اجرا به‌صورت خودکار منتقل می‌شود.

## نکات

- رمز VNC حداکثر ۸ کاراکتر است؛ فیلد رمز بدون ماسک نمایش داده می‌شود و بعد از موفقیت پاک می‌شود.
- تغییر پورت، رمز یا ری‌استارت سرویس باعث قطع اتصال‌های زنده‌ی VNC می‌شود.
- فونت‌های همراه `Unbounded`، `Chakra Petch` و `JetBrains Mono` هستند و لودر آن‌ها را در `~/.local/share/fonts/clotvnc` نصب می‌کند.

</div>
