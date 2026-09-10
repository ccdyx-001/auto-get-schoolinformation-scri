import json
import os

HISTORY_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "history.json")


def load_history():
    """加载已发送通知历史"""
    if os.path.exists(HISTORY_FILE):
        with open(HISTORY_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    return {}


def save_history(history):
    """保存通知历史"""
    with open(HISTORY_FILE, "w", encoding="utf-8") as f:
        json.dump(history, f, ensure_ascii=False, indent=2)


def filter_new_notices(notices):
    """
    只筛选出新通知（使用 URL 作为唯一标识），**此处不写入历史**。

    与旧版的区别：旧版在去重阶段就把通知记进历史，一旦邮件发送失败，
    这些通知会被误记为"已发送"，导致永远不会再推送。
    现在记账交给 mark_as_sent()，由主程序在推送成功后调用；
    发送失败则不记账，下次运行会自动补发。
    """
    history = load_history()
    new_notices = []
    for n in notices:
        uid = n["url"]
        if uid not in history:
            new_notices.append(n)
    return new_notices


def mark_as_sent(notices):
    """把通知记入"已发送"历史（必须在推送成功之后调用）"""
    if not notices:
        return
    history = load_history()
    for n in notices:
        uid = n["url"]
        history[uid] = {
            "title": n["title"],
            "date": n["date"],
            "source": n["source"],
            "section": n.get("section", ""),
        }
    save_history(history)
