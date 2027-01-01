
import json
import time
import threading
import psutil
import pygetwindow as gw
from datetime import datetime
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from webdriver_manager.chrome import ChromeDriverManager

# ==================================================
# CONFIG
# ==================================================
ALLOWED_SITE = "www.onlineksrtcswift.com"
LOG_FILE = "activity_log.json"
CHECK_INTERVAL = 1  # seconds

# ==================================================
# APPLICATION CATEGORY MAP
# ==================================================
CATEGORIES = {
    "browser": ["chrome", "edge", "firefox", "brave", "opera", "safari"],
    "code_editor": ["vscode", "pycharm", "intellij", "code"],
    "text_editor": ["notepad", "textedit", "gedit"],
    "game": ["steam", "valorant", "csgo"],
    "media": ["vlc", "spotify"],
    "terminal": ["terminal", "cmd", "powershell", "iterm"]
}

# ==================================================
# JSON LOGGER (THREAD SAFE)
# ==================================================
log_lock = threading.Lock()

def log_event(event_type, details):
    entry = {
        "timestamp": datetime.now().isoformat(),
        "event": event_type,
        "details": details
    }

    with log_lock:
        try:
            with open(LOG_FILE, "r", encoding="utf-8") as f:
                data = json.load(f)
        except:
            data = []

        data.append(entry)

        with open(LOG_FILE, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=4)

# ==================================================
# CATEGORY DETECTOR
# ==================================================
def get_category(app_name: str) -> str:
    app_name = app_name.lower()
    for category, keywords in CATEGORIES.items():
        if any(k in app_name for k in keywords):
            return category
    return "other"

# ==================================================
# ACTIVE APPLICATION DETECTOR (MAC / WIN / LINUX SAFE)
# ==================================================
def get_active_application():
    try:
        window = gw.getActiveWindow()
    except:
        return None, None

    if not window:
        return None, None

    try:
        title = window.title
        if callable(title):  # macOS fix
            title = title()
    except:
        return None, None

    if not title:
        return None, None

    title_lower = title.lower()

    for proc in psutil.process_iter(['name']):
        try:
            pname = proc.info['name']
            if pname and pname.lower() in title_lower:
                return pname, title
        except:
            pass

    return title, title

# ==================================================
# SYSTEM APPLICATION MONITOR THREAD
# ==================================================
def system_app_monitor():
    last_app = None

    while True:
        time.sleep(CHECK_INTERVAL)

        app_name, window_title = get_active_application()
        if not app_name:
            continue

        if app_name != last_app:
            log_event(
                "ACTIVE_APPLICATION_CHANGED",
                {
                    "application": app_name,
                    "window_title": window_title,
                    "category": get_category(app_name)
                }
            )
            last_app = app_name

# ==================================================
# BROWSER MONITOR THREAD (NEW TAB & NEW WINDOW URL)
# ==================================================

def browser_monitor():
    options = webdriver.ChromeOptions()
    options.add_argument("--disable-infobars")
    options.add_argument("--disable-notifications")

    driver = webdriver.Chrome(
        service=Service(ChromeDriverManager().install()),
        options=options
    )

    driver.get(f"https://{ALLOWED_SITE}")
    log_event("BROWSER_SESSION_START", {"allowed_site": ALLOWED_SITE})

    last_url = driver.current_url
    known_handles = set(driver.window_handles)

    try:
        while True:
            time.sleep(CHECK_INTERVAL)

            # ---------------------------
            # ACTIVE TAB URL
            # ---------------------------
            try:
                current_url = driver.current_url
                if current_url != last_url:
                    domain = current_url.split("//")[-1].split("/")[0]

                    log_event(
                        "ACTIVE_BROWSER_URL",
                        {
                            "url": current_url,
                            "domain": domain
                        }
                    )
                    last_url = current_url
            except:
                pass

            # ---------------------------
            # NEW TAB / WINDOW
            # ---------------------------
            current_handles = set(driver.window_handles)
            new_handles = current_handles - known_handles

            for handle in new_handles:
                driver.switch_to.window(handle)
                time.sleep(0.5)

                try:
                    url = driver.current_url
                    domain = url.split("//")[-1].split("/")[0]
                except:
                    url = "unknown"
                    domain = "unknown"

                log_event(
                    "NEW_TAB_OR_WINDOW_OPENED",
                    {
                        "url": url,
                        "domain": domain
                    }
                )

            known_handles = current_handles

    except Exception as e:
        log_event("BROWSER_ERROR", {"error": str(e)})
    finally:
        driver.quit()

# ==================================================
# MAIN ENTRY POINT
# ==================================================
if __name__ == "__main__":
    log_event("SESSION_START", {"status": "monitoring started"})

    t_browser = threading.Thread(target=browser_monitor, daemon=True)
    t_system = threading.Thread(target=system_app_monitor, daemon=True)

    t_browser.start()
    t_system.start()

    print("Monitoring started (Browser + System Apps)")
    print("Press CTRL+C to stop")

    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        log_event("SESSION_END", {"status": "manual stop"})
        print("Monitoring stopped")


