from django.contrib import admin
from django.urls import path

from myapp import views

urlpatterns = [
    # path('update_pass/', views.update_pass),
    path('login_get/', views.login_get),
    path('logouts/', views.logouts),
    path('login_post/', views.login_post),

    path('admin_home/', views.admin_home),
    path('verify_parent/', views.verify_parent),
    path('accept_parent/<id>', views.accept_parent),
    path('reject_parent/<id>', views.reject_parent),
    path('block_parent/<id>', views.block_parent),
    path('unblock_parent/<id>', views.unblock_parent),
    path('admin_view_children/<id>', views.admin_view_children),
    path('admin_view_tips/', views.admin_view_tips),
    path('view_feedback/', views.view_feedback),
    path('view_complaint/', views.view_complaint),
    path('view_complaint/', views.view_complaint),
    path('send_reply_post/', views.send_reply_post),
    path('send_reply/<id>', views.send_reply),
    path('add_tips/', views.add_tips),
    path('add_tip_post/', views.add_tip_post),
    path('edit_tips/<id>', views.edit_tips),
    path('edit_tip_post/', views.edit_tip_post),
    path('delete_tips/<id>', views.delete_tips),
    path('chat_parent/<id>', views.chat_parent),
    path('chat_view_parent/', views.chat_view_parent),
    path('chat_send/<msg>', views.chat_send),


    path('flutter_login/', views.flutter_login),
    path('parent_register/', views.parent_register),
    path('add_child/', views.add_child),
    path('view_children/', views.view_children),
    path('send_complaint/', views.send_complaint),
    path('parent_view_complaint/', views.parent_view_complaint),
    path('send_feedback/', views.send_feedback),
    path('parent_view_tips/', views.parent_view_tips),
    path('parent_changepassword/', views.parent_changepassword),
    path('user_viewchat', views.user_viewchat),
    path('user_sendchat', views.user_sendchat),
    path('get_activity_logs/', views.get_activity_logs),
    path('get_blocked_sites/', views.get_blocked_sites),
    path('add_blocked_site_post/', views.add_blocked_site_post),
    path('remove_blocked_site/', views.remove_blocked_site),

]
