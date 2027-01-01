import platform
import csv
import os
import sys
import ctypes
import tkinter as tk
from tkinter import filedialog, messagebox
import schedule
import time
import threading

# --- Configuration ---
REDIRECT_IP = "127.0.0.1"
csv_file_path = r"G:\BTech\child_online_safety\child_online_safety_web\track\blocked_sites.csv"
status = False  # Global flag to control the scheduler logic

sitelist=[]
def is_admin():
    try:
        if platform.system() == "Windows":
            return ctypes.windll.shell32.IsUserAnAdmin() != 0
        else:
            return os.getuid() == 0
    except AttributeError:
        return False


def get_hosts_path():
    return r"C:\Windows\System32\drivers\etc\hosts" if platform.system() == "Windows" else "/etc/hosts"


def load_sites_from_csv(path):
    sites = []
    if not path or not os.path.exists(path):
        return sites
    try:
        with open(path, newline="", encoding="utf-8") as file:
            reader = csv.DictReader(file)
            for row in reader:
                site = row.get("site")
                if site: sites.append(site.strip())
    except Exception as e:
        print(f"Error reading CSV: {e}")
    return sites


def block_sites():
    """Background task triggered by the scheduler."""
    global status
    global  sitelist
    if not status or not csv_file_path:
        return

    sites = load_sites_from_csv(csv_file_path)
    print(sites)
    print(sitelist)
    if sitelist==[]:
        for i in sites:
            sitelist.append(i)
    else:
        if sitelist!=sites:
            newlist=sitelist
            sitelist=[]
            for i in sites:
                if i in newlist:
                    newlist.remove(i)
                else:
                    print("new process blocked",i)
                sitelist.append(i)
            for i in newlist:

                unblock_sites1(i)

    hosts_path = get_hosts_path()
    try:
        with open(hosts_path, "r") as file:
            content = file.read()

        # Only write if changes are needed to minimize disk I/O
        with open(hosts_path, "a") as file:
            for site in sites:
                if site and site not in content:
                    file.write(f"{REDIRECT_IP} {site}\n")
        print(f"[{time.strftime('%H:%M:%S')}] Scheduler: Syncing blocked sites...")
    except PermissionError:
        print("Permission Error: Background task failed to write to hosts.")


def unblock_sites():
    """Stops the scheduler and cleans the hosts file."""
    global status
    status = False  # Stop the scheduler logic

    if not csv_file_path:
        return messagebox.showwarning("Warning", "No CSV was selected.")

    sites = load_sites_from_csv(csv_file_path)
    hosts_path = get_hosts_path()

    try:
        with open(hosts_path, "r") as file:
            lines = file.readlines()

        with open(hosts_path, "w") as file:
            for line in lines:
                # Keep the line only if none of our target sites are in it
                if not any(site in line for site in sites if site):
                    file.write(line)

        status_label.config(text="Status: Stopped & Restored", fg="#ef4444")
        messagebox.showinfo("Success", "Scheduler stopped and access restored.")
    except PermissionError:
        messagebox.showerror("Permission Error", "Please run this script as Administrator.")


def unblock_sites1(site):
    """Stops the scheduler and cleans the hosts file."""

    sites = [site]
    hosts_path = get_hosts_path()

    try:
        with open(hosts_path, "r") as file:
            lines = file.readlines()

        with open(hosts_path, "w") as file:
            for line in lines:
                # Keep the line only if none of our target sites are in it
                if not any(site in line for site in sites if site):
                    file.write(line)
        print(site,"unblocked")
        # status_label.config(text="Status: Stopped & Restored", fg="#ef4444")
        # messagebox.showinfo("Success", "Scheduler stopped and access restored.")
    except PermissionError:
       print("Permission Error", "Please run this script as Administrator.")
    except Exception as e:
        print(e)


def run_scheduler():
    # Schedule the block task to run every 10 seconds
    schedule.every(10).seconds.do(block_sites)

    while True:
        # Only run pending tasks if status is True
        if status:
            schedule.run_pending()
        time.sleep(1)


def select_csv():
    global csv_file_path, status
    # path = filedialog.askopenfilename(title="Select CSV file", filetypes=[("CSV Files", "*.csv")])
    # if path:
    csv_file_path = r"G:\BTech\child_online_safety\child_online_safety_web\track\blocked_sites.csv"
    status = True
    status_label.config(text=f"✓ Monitoring: {os.path.basename(csv_file_path)}", fg="#10b981")
    # Run once immediately
    block_sites()


# --- UI Setup ---
if __name__ == "__main__":
    if platform.system() == "Windows" and not is_admin():
        ctypes.windll.shell32.ShellExecuteW(None, "runas", sys.executable, " ".join(sys.argv), None, 1)
        sys.exit()

    # Launch background thread
    daemon_thread = threading.Thread(target=run_scheduler, daemon=True)
    daemon_thread.start()

    root = tk.Tk()
    root.title("Admin | Site Controller")
    # FIXED: Corrected "400(320" to "400x320"
    root.geometry("400x320")
    root.configure(bg="#1e293b")

    tk.Label(root, text="System Firewall", font=("Arial", 18, "bold"), bg="#1e293b", fg="#f8fafc").pack(pady=20)

    btn_style = {"font": ("Arial", 10, "bold"), "width": 25, "pady": 8, "cursor": "hand2", "bd": 0}

    tk.Button(root, text="1. START", command=select_csv, bg="#334155", fg="white", **btn_style).pack(
        pady=5)
    tk.Button(root, text="2. RESTORE & STOP", command=unblock_sites, bg="#10b981", fg="white", **btn_style).pack(pady=5)

    status_label = tk.Label(root, text="Status: Idle", bg="#1e293b", fg="#64748b", font=("Arial", 9, "italic"))
    status_label.pack(pady=20)

    root.mainloop()