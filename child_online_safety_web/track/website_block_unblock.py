# from csv file 

import platform
import csv
import os

REDIRECT_IP = "127.0.0.1"
CSV_FILE = r"G:\BTech\child_online_safety\child_online_safety_web\track\blocked_sites.csv"


def get_hosts_path():
    system = platform.system()
    if system == "Windows":
        return r"C:\Windows\System32\drivers\etc\hosts"
    else:
        return "/etc/hosts"


def load_blocked_sites_from_csv(csv_file):
    sites = []
    if not os.path.exists(csv_file):
        print(f"❌ CSV file not found: {csv_file}")
        return sites

    with open(csv_file, newline="", encoding="utf-8") as file:
        reader = csv.DictReader(file)
        for row in reader:
            site = row.get("site")
            if site:
                sites.append(site.strip())

    return sites


def block_sites():
    blocked_sites = load_blocked_sites_from_csv(CSV_FILE)
    if not blocked_sites:
        print("❌ No sites to block")
        return

    hosts_path = get_hosts_path()

    with open(hosts_path, "r+") as file:
        content = file.read()
        for site in blocked_sites:
            entry = f"{REDIRECT_IP} {site}\n"
            if site not in content:
                file.write(entry)

    print("✅ Websites blocked successfully from CSV")


def unblock_sites():
    blocked_sites = load_blocked_sites_from_csv(CSV_FILE)
    if not blocked_sites:
        print("❌ No sites to unblock")
        return

    hosts_path = get_hosts_path()

    with open(hosts_path, "r") as file:
        lines = file.readlines()

    with open(hosts_path, "w") as file:
        for line in lines:
            if not any(site in line for site in blocked_sites):
                file.write(line)

    print("✅ Websites unblocked successfully from CSV")


if __name__ == "__main__":
    # block_sites()
    unblock_sites()


# --------------------------------------------------------------------------


# from direct list 


# import os
# import platform

# BLOCKED_SITES = [
#     "facebook.com",
#     "www.facebook.com",
#     "youtube.com",
#     "www.youtube.com",
#     "instagram.com",
#     "www.instagram.com"
# ]

# REDIRECT_IP = "127.0.0.1"

# def get_hosts_path():
#     system = platform.system()
#     if system == "Windows":
#         return r"C:\Windows\System32\drivers\etc\hosts"
#     else:
#         return "/etc/hosts"

# def block_sites():
#     hosts_path = get_hosts_path()

#     with open(hosts_path, "r+") as file:
#         content = file.read()
#         for site in BLOCKED_SITES:
#             entry = f"{REDIRECT_IP} {site}\n"
#             if site not in content:
#                 file.write(entry)

#     print("✅ Websites blocked successfully")


# def unblock_sites():
#     hosts_path = get_hosts_path()

#     with open(hosts_path, "r") as file:
#         lines = file.readlines()

#     with open(hosts_path, "w") as file:
#         for line in lines:
#             if not any(site in line for site in BLOCKED_SITES):
#                 file.write(line)

#     print("✅ Websites unblocked")




# if __name__ == "__main__":
#     # block_sites()
#     unblock_sites()



# # run : 

# # sudo /opt/anaconda3/envs/Conda_python_31211_drowsy/bin/python \
# # /Users/shijojohn/Downloads/ipcam/website_block_unblock.py
