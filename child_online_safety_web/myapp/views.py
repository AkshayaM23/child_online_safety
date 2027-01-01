import csv
import os
from datetime import datetime
import json
from django.contrib.auth.models import User,Group
from django.contrib import messages
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.decorators import login_required
from django.contrib.auth.hashers import make_password
from django.db.models import Q, Avg
from django.http import JsonResponse, HttpResponse, HttpResponseNotFound
from django.shortcuts import render, redirect

from child_online_safety_web import settings
from myapp.models import *

# Create your views here.
def logouts(request):
    logout(request)
    return redirect('/myapp/login_get/')

def login_get(request):
    return render(request,'login_index.html')

def login_post(request):
    username=request.POST['username']
    password=request.POST['password']
    user=authenticate(request,username=username,password=password)
    print(user)
    if user is not None:
        if user.groups.filter(name='Admin').exists():
            login(request,user)
            return redirect('/myapp/admin_home/')
        else:
            messages.error(request,"invalid username or password")
            return redirect('/myapp/login_get/')
    messages.error(request, "invalid username or password")
    return redirect('/myapp/login_get/')

#====================================================ADMIN==============================================================
#====================================================ADMIN==============================================================
#====================================================ADMIN==============================================================
#====================================================ADMIN==============================================================
@login_required(login_url='/myapp/login_get/')
def admin_home(request):
    parent_count = parent_table.objects.count()
    verified_count = parent_table.objects.filter(status='Parent').count()
    profile_verification_rate = (verified_count / parent_count * 100) if parent_count > 0 else 0

    total_complaints = complaint_table.objects.count()
    pending_complaints = complaint_table.objects.filter(reply='pending').count()
    resolved_count = complaint_table.objects.filter(status = 'resolved').count()
    complaint_resolution_rate = (resolved_count / total_complaints * 100) if total_complaints > 0 else 0

    # tips_readability = 85
    total_feedback = feedback_table.objects.count()
    # Example: feedback_pct = (Feedback.objects.filter(sentiment='positive').count() / total_feedback * 100)
    feedback_pct = 85 # Placeholder logic
    tips_count = tip_table.objects.count()

    context = {
        'parent_count': parent_count,
        'profile_verification_rate': round(profile_verification_rate, 1),
        'complaint_resolution_rate': round(complaint_resolution_rate, 1),
        # 'tips_readability': tips_readability,
        'pending_complaints': pending_complaints,
        'feedback_pct': feedback_pct,
        'tips_count': tips_count,
    }

    return render(request, 'admin_home.html', context)

@login_required(login_url='/myapp/login_get/')
def verify_parent(request):
    ob=parent_table.objects.all()
    pnd=parent_table.objects.filter(status='pending')
    return render(request,'verify_parent.html',{"data":ob,'pnd':pnd})

@login_required(login_url='/myapp/login_get/')
def accept_parent(request,id):
    ob=parent_table.objects.get(id=id)
    ob.status='Parent'
    ob.save()
    return redirect('/myapp/verify_parent/#about')

@login_required(login_url='/myapp/login_get/')
def reject_parent(request,id):
    ob=parent_table.objects.get(id=id)
    ob.status='Rejected'
    ob.save()
    return redirect('/myapp/verify_parent/#about')

@login_required(login_url='/myapp/login_get/')
def block_parent(request,id):
    ob=parent_table.objects.get(id=id)
    ob.status='Blocked'
    ob.save()
    return redirect('/myapp/verify_parent/#about')

@login_required(login_url='/myapp/login_get/')
def unblock_parent(request,id):
    ob=parent_table.objects.get(id=id)
    ob.status='Parent'
    ob.save()
    return redirect('/myapp/verify_parent/#about')

@login_required(login_url='/myapp/login_get/')
def admin_view_children(request,id):
    ob=child_table.objects.filter(PARENT=id)
    return render(request,'view_children.html',{"data":ob})

@login_required(login_url='/myapp/login_get/')
def admin_view_tips(request):
    ob=tip_table.objects.all()
    return render(request,'view_tips.html',{"data":ob})

@login_required(login_url='/myapp/login_get/')
def add_tips(request):
    return render(request,'add_tips.html')

@login_required(login_url='/myapp/login_get/')
def add_tip_post(request):
    tip=request.POST['tip']
    details=request.POST['details']
    date=datetime.now().date()
    ob=tip_table()
    ob.tip=tip
    ob.details=details
    ob.date=date
    ob.save()
    return redirect('/myapp/admin_view_tips/#about')

@login_required(login_url='/myapp/login_get/')
def edit_tips(request,id):
    request.session['tid']=id
    ob=tip_table.objects.get(id=id)
    return render(request,'edit_tips.html',{"data":ob})

@login_required(login_url='/myapp/login_get/')
def edit_tip_post(request):
    tid=request.session['tid']
    tip=request.POST['tip']
    details=request.POST['details']
    ob = tip_table.objects.get(id=tid)
    ob.tip=tip
    ob.details=details
    ob.save()
    return redirect('/myapp/admin_view_tips/#about')

@login_required(login_url='/myapp/login_get/')
def delete_tips(request,id):
    ob = tip_table.objects.get(id=id)
    ob.delete()
    return redirect('/myapp/admin_view_tips/#about')

@login_required(login_url='/myapp/login_get/')
def view_feedback(request):
    ob=feedback_table.objects.all()
    return render(request,'view_feedback.html',{"data":ob})

@login_required(login_url='/myapp/login_get/')
def view_complaint(request):
    ob=complaint_table.objects.all()
    return render(request,'view_complaint.html',{"data":ob})

@login_required(login_url='/myapp/login_get/')
def send_reply(request,id):
    request.session['cid']=id
    return render(request,'send_reply.html')

@login_required(login_url='/myapp/login_get/')
def send_reply_post(request):
    id=request.session['cid']
    reply=request.POST['reply']
    ob = complaint_table.objects.get(id=id)
    ob.reply=reply
    ob.status='resolved'
    ob.save()
    return redirect('/myapp/view_complaint/#about')

@login_required(login_url='/myapp/login_get/')
def chat_parent(request,id):
    request.session["parentlid"] = id
    print("***************************************************",id)
    plid = str(request.session["parentlid"])
    request.session["new"] = plid
    qry = parent_table.objects.get(LOGIN=plid)
    photo_url = request.build_absolute_uri(qry.photo.url)
    print(photo_url)
    return render(request, "chat.html", {'photo':photo_url, 'name': qry.name, 'toid': str(plid)})

def chat_view_parent(request):
    fromid = 1
    toid = request.session["parentlid"]
    qry = parent_table.objects.get(LOGIN=request.session["parentlid"])
    from django.db.models import Q
    photo_url = request.build_absolute_uri(qry.photo.url)
    res = chat_table.objects.filter(Q(FROM_USER=fromid, TO_USER=toid) | Q(FROM_USER=toid, TO_USER=fromid)).order_by('id')
    l = []

    for i in res:
        # print("*****************************************")
        # print(i.message)
        l.append({"id": i.id, "message": i.message, "to": i.TO_USER.id, "date": i.date, "from": i.FROM_USER.id})

    return JsonResponse({'photo': str(photo_url), "data": l, 'name': qry.name, 'toid': str(request.session["parentlid"])})


def chat_send(request, msg):
    lid = 1
    toid = request.session["parentlid"]
    message = msg

    import datetime
    d = datetime.datetime.now().date()
    chatobt = chat_table()
    chatobt.message = message
    chatobt.TO_USER = User.objects.get(id=toid)
    chatobt.FROM_USER = User.objects.get(id=1)
    chatobt.date = d
    chatobt.save()
    return JsonResponse({"status": "ok"})

#---------------=========================================FLUTTER========================================================
#---------------=========================================FLUTTER========================================================
#---------------=========================================FLUTTER========================================================
#---------------=========================================FLUTTER========================================================
#---------------=========================================FLUTTER========================================================

def parent_register(request):
    name=request.POST['name']
    email=request.POST['email']
    gender=request.POST['gender']
    phone=request.POST['phone']
    dob=request.POST['dob']
    district=request.POST['district']
    place=request.POST['place']
    pin=request.POST['pin']
    username=request.POST['username']
    password=request.POST['password']
    photo=request.FILES['photo']
    idproof=request.FILES['adproof']

    ab = User.objects.create(username=username, password=make_password(password), email=email, first_name=name)
    ab.groups.add(Group.objects.get(name="Parent"))
    ob=parent_table()
    ob.LOGIN=ab
    ob.name=name
    ob.email=email
    ob.contact=phone
    ob.dob=dob
    ob.gender=gender
    ob.photo=photo
    ob.idproof=idproof
    ob.district=district
    ob.place=place
    ob.pin=pin
    ob.status='pending'
    ob.save()
    return JsonResponse({"status":"ok"})

def flutter_login(request):
    print(request.POST)
    username=request.POST['uname']
    password=request.POST['psw']
    user=authenticate(request,username=username,password=password)
    if user is not None:
        if user.groups.filter(name='Parent').exists():
            ob=parent_table.objects.get(LOGIN=user.id)
            if ob.status == 'Parent':
                login(request,user)
                return JsonResponse({"status":"ok","lid":user.id,"type":'parent'})
            else:
                return JsonResponse({"status": "na"})
        else:
            return JsonResponse({"status":"na"})
    return JsonResponse({"status":"na"})

def add_child(request):
    lid=request.POST['lid']
    name=request.POST['name']
    gender=request.POST['gender']
    dob=request.POST['dob']
    photo=request.FILES['photo']
    ob=child_table()
    ob.name=name
    ob.gender=gender
    ob.dob=dob
    ob.photo=photo
    ob.PARENT=parent_table.objects.get(LOGIN=lid)
    ob.save()
    return JsonResponse({"status":"ok"})

def view_children(request):
    lid=request.POST['lid']
    l=[]
    ob=child_table.objects.filter(PARENT__LOGIN_id=lid)
    for i in ob:
        photo_url = request.build_absolute_uri(i.photo.url)
        l.append({"id":str(i.id),
                  "name":i.name,
                  "gender":i.gender,
                  "dob":str(i.dob),
                  "photo":str(photo_url)
                  })
    return JsonResponse({"status":"ok","data":l})

def send_complaint(request):
    lid=request.POST['lid']
    complaint=request.POST['complaint']
    ob = complaint_table()
    ob.PARENT=parent_table.objects.get(LOGIN=lid)
    ob.complaint=complaint
    ob.date=datetime.now().today()
    ob.reply="pending"
    ob.save()
    return JsonResponse({"status":"ok"})

def parent_view_complaint(request):
    lid=request.POST['lid']
    l=[]
    var=complaint_table.objects.filter(PARENT__LOGIN_id=lid)
    for i in var:
        l.append({
            'id': str(i.id),
            'complaint':str(i.complaint),
            'date':str(i.date),
            'reply':str(i.reply),
        })
    return JsonResponse({'status':'ok','data':l})

def send_feedback(request):
    lid=request.POST['lid']
    feedback=request.POST['feedback']
    rating=request.POST['rating']
    date=datetime.today()
    ob=feedback_table()
    ob.feedback = feedback
    ob.rating = rating
    ob.PARENT=parent_table.objects.get(LOGIN_id=lid)
    ob.date=date
    ob.save()
    return JsonResponse({"status":"ok"})

def parent_view_tips(request):
    l=[]
    var=tip_table.objects.all()
    for i in var:
        l.append({
            'id': str(i.id),
            'tip':str(i.tip),
            'date':str(i.date),
            'details':str(i.details),
        })
    return JsonResponse({'status':'ok','data':l})

def parent_changepassword(request):
    lid=request.POST['lid']
    current_password = request.POST['current_password']
    new_password = request.POST['new_password']

    user = User.objects.get(id=lid)
    if not user.check_password(current_password):
        return JsonResponse({
            "status": "error",
            "message": "Current password is incorrect."
        }, status=401) # Unauthorized

    user.set_password(new_password)
    user.save()

    return JsonResponse({
        "status": "ok",
        "message": "Password updated successfully. Please log in with your new password."
    })

def user_viewchat(request):
    fromid = request.POST["from_id"]
    toid =1
    res = chat_table.objects.filter(Q(FROM_USER_id=fromid, TO_USER_id=toid) | Q(FROM_USER_id=toid, TO_USER_id=fromid)).order_by("id")
    l = []
    for i in res:
        l.append({"id": str(i.id), "msg": i.message, "from":str(i.FROM_USER_id), "date": i.date, "to": str(i.TO_USER_id)})
    return JsonResponse({"status":"ok",'data':l})

def user_sendchat(request):
    FROM_id=request.POST['from_id']
    TOID_id=1
    msg=request.POST['message']

    from  datetime import datetime
    c=chat_table()
    c.FROM_USER_id=FROM_id
    c.TO_USER_id=TOID_id
    c.message=msg
    c.date=datetime.now()
    c.save()
    return JsonResponse({'status':"ok"})

#=====================================================MAIN==============================================================
#=====================================================MAIN==============================================================
#=====================================================MAIN==============================================================
#=====================================================MAIN==============================================================
#=====================================================MAIN==============================================================

def get_activity_logs(request):
    file_path = os.path.join('track', 'activity_log.json')
    page = int(request.GET.get('page', 1))
    search_date = request.GET.get('date', None)
    limit = 25
    start = (page - 1) * limit
    end = start + limit

    if not os.path.exists(file_path):
        return HttpResponseNotFound("Log file not found.")

    try:
        with open(file_path, 'r') as f:
            data = json.load(f)

        if isinstance(data, list):
            # Filter by date if provided
            if search_date:
                data = [log for log in data if log['timestamp'].startswith(search_date)]

            # Process each log to detect late night activity
            for log in data:
                try:
                    dt = datetime.fromisoformat(log['timestamp'])

                    # Logic: 10 PM (22) or later OR before 5 AM (05)
                    print(dt.hour)
                    print(int(dt.hour) >= int(22) or int(dt.hour) < int(5))
                    print("************************************")
                    if int(dt.hour) >= int(22) or int(dt.hour) < int(5):
                        log['is_late_night'] = True
                    else:
                        log['is_late_night'] = False
                except Exception as e:
                    print(e)
                    log['is_late_night'] = False

            data.reverse()
            paginated_data = data[start:end]

            return JsonResponse({
                "logs": paginated_data,
                "has_more": len(data) > end
            }, safe=False)

    except Exception as e:
        return JsonResponse({"error": str(e)}, status=500)


def get_blocked_sites(request):
    file_path = os.path.join('track', 'blocked_sites.csv')

    if not os.path.exists(file_path):
        return HttpResponseNotFound("CSV file not found.")

    blocked_list = []
    try:
        with open(file_path, mode='r', encoding='utf-8') as f:
            # Assuming CSV format: site_name,url,reason
            reader = csv.DictReader(f)
            for row in reader:
                blocked_list.append(row)
                print(blocked_list)
                print("***********************************************************")

        return JsonResponse(blocked_list, safe=False)
    except Exception as e:
        return JsonResponse({"error": str(e)}, status=500)

def add_blocked_site_post(request):
    site_url = request.POST.get('site_url')
    file_path = os.path.join('track', 'blocked_sites.csv')
    os.makedirs(os.path.dirname(file_path), exist_ok=True)
    fieldnames = ['site']
    try:
        file_exists = os.path.isfile(file_path)
        needs_newline = False
        if file_exists and os.path.getsize(file_path) > 0:
            with open(file_path, 'rb+') as f:
                f.seek(-1, os.SEEK_END)
                if f.read(1) != b'\n':
                    needs_newline = True
        with open(file_path, mode='a', newline='', encoding='utf-8') as f:
            if needs_newline:
                f.write('\n')
            writer = csv.DictWriter(f, fieldnames=fieldnames)
            if not file_exists or os.path.getsize(file_path) == 0:
                writer.writeheader()
            writer.writerow({
                'site': site_url,
            })
        return JsonResponse({"status": "ok"})
    except Exception as e:
        return JsonResponse({"status": "error", "message": str(e)}, status=500)

def remove_blocked_site(request):
    site_url = request.POST.get('site_url')
    file_path = os.path.join('track', 'blocked_sites.csv')
    if not os.path.exists(file_path):
        return JsonResponse({"status": "error", "message": "File not found"}, status=404)
    try:
        updated_rows = []
        fieldnames = ['site']

        # 1. Read the existing data
        with open(file_path, mode='r', encoding='utf-8') as f:
            reader = csv.DictReader(f)
            for row in reader:
                # Keep only rows that do NOT match the URL we want to delete
                if row['site'] != site_url:
                    updated_rows.append(row)

        # 2. Overwrite the file with the remaining data
        with open(file_path, mode='w', newline='', encoding='utf-8') as f:
            writer = csv.DictWriter(f, fieldnames=fieldnames)
            writer.writeheader()
            writer.writerows(updated_rows)

        return JsonResponse({"status": "ok"})
    except Exception as e:
        return JsonResponse({"status": "error", "message": str(e)}, status=500)