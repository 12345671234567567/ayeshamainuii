import asyncio
import copy
import hashlib
import json
import os
import re
import secrets
import time
import traceback
import urllib.request
from pathlib import Path
from typing import Any, Dict

import discord
from discord import app_commands
from fastapi import FastAPI, HTTPException, Request
import uvicorn

# ---------------- CONFIG ----------------
DISCORD_TOKEN = os.getenv("DISCORD_TOKEN", "YOUR_BOT_TOKEN_HERE")
ADMIN_ROLE_NAME = os.getenv("ADMIN_ROLE_NAME", "Admin")
OWNER_IDS = {
    x.strip() for x in os.getenv("OWNER_IDS", "").split(",") if x.strip()
}
PANEL_ROLE_IDS = {
    x.strip() for x in os.getenv("PANEL_ROLE_IDS", "").split(",") if x.strip()
}
MOBILE_ROLE_IDS = {
    x.strip() for x in os.getenv("MOBILE_ROLE_IDS", "").split(",") if x.strip()
}
SKIN_CHANGER_ROLE_IDS = {
    x.strip() for x in os.getenv("SKIN_CHANGER_ROLE_IDS", "").split(",") if x.strip()
}
MOBILE_SKIN_CHANGER_ROLE_IDS = {
    x.strip() for x in os.getenv("MOBILE_SKIN_CHANGER_ROLE_IDS", "").split(",") if x.strip()
}
OWNER_ROLE_IDS = {
    x.strip() for x in os.getenv("OWNER_ROLE_IDS", "").split(",") if x.strip()
}
API_SECRET = os.getenv("API_SECRET", "change_this_secret_key")
PUBLIC_BASE_URL = os.getenv("PUBLIC_BASE_URL", "").rstrip("/")
LOG_WEBHOOK_URL = os.getenv("LOG_WEBHOOK_URL", "").strip()
LOG_CHANNEL_ID = os.getenv("LOG_CHANNEL_ID", "1582744792507621487").strip()
PORT = int(os.getenv("PORT", "8000"))

DATA_FILE = Path("data.json")
PAYLOAD_MAIN_FILE = Path("payload.lua")
PAYLOAD_MOBILE_FILE = Path("payload_mobile.lua")
PAYLOAD_SKIN_CHANGER_FILE = Path("payload_skin_changer.lua")
PAYLOAD_MOBILE_SKIN_CHANGER_FILE = Path("payload_mobile_skin_changer.lua")

# Wicked / Ariana Grande (Glinda & Elphaba) theme
PANEL_CUTE_GIF_URL = (
    "https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExaTNrZ3J5NmZsMWFlYTJtODEwM281cHBoaXhwdmF3Yzk2c3VobG9zcyZlcD12MV9naWZzX3NlYXJjaCZjdD1n/Lgkh9ovlZtAGivv2u3/giphy.gif"
)
GLINDA_GIF_URL = os.getenv("GLINDA_GIF_URL", PANEL_CUTE_GIF_URL).strip() or PANEL_CUTE_GIF_URL
ELPHABA_GIF_URL = os.getenv("ELPHABA_GIF_URL", PANEL_CUTE_GIF_URL).strip() or PANEL_CUTE_GIF_URL

GLINDA_PINK_COLOR = discord.Color.from_rgb(255, 110, 199)      # bubble pink
GLINDA_SOFT_COLOR = discord.Color.from_rgb(255, 165, 222)      # soft glinda pink
ELPHABA_GREEN_COLOR = discord.Color.from_rgb(46, 204, 113)     # emerald green
ELPHABA_DARK_COLOR = discord.Color.from_rgb(30, 132, 73)       # deep oz green
GREEN_PINK_COLOR = GLINDA_PINK_COLOR


def _hash_password(password: str, salt: str | None = None) -> tuple[str, str]:
    use_salt = salt or secrets.token_hex(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), use_salt.encode("utf-8"), 100_000).hex()
    return digest, use_salt


def _verify_password(password: str, stored_hash: str, salt: str) -> bool:
    computed, _ = _hash_password(password, salt)
    return secrets.compare_digest(computed, stored_hash)


# ---------------- STORAGE ----------------
def load_db() -> Dict[str, Any]:
    default_db = {"keys": {}, "configs": {}, "users": {}, "logs": {}}
    if not DATA_FILE.exists():
        return default_db
    try:
        loaded = json.loads(DATA_FILE.read_text(encoding="utf-8"))
        if not isinstance(loaded, dict):
            return default_db
        loaded.setdefault("keys", {})
        loaded.setdefault("configs", {})
        loaded.setdefault("users", {})
        loaded.setdefault("logs", {})
        return loaded
    except Exception:
        return default_db


def save_db(db: Dict[str, Any]) -> None:
    DATA_FILE.write_text(json.dumps(db, indent=2), encoding="utf-8")


db = load_db()


def _kick_watcher(key: str, hwid: str) -> str:
    body = json.dumps(json.dumps({"key": key, "hwid": hwid}))
    return f"""task.spawn(function()
    local hs = game:GetService("HttpService")
    local req = request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request) or http_request
    local player = game:GetService("Players").LocalPlayer
    while req and task.wait(3) do
        local ok, data = pcall(function()
            local res = req({{ Url = "{PUBLIC_BASE_URL}/heartbeat", Method = "POST", Headers = {{ ["Content-Type"] = "application/json" }}, Body = {body} }})
            return hs:JSONDecode(res.Body)
        end)
        if ok and type(data) == "table" and data.kick then
            local reason = data.reason or "You have been kicked by ayesha staff."
            pcall(function() player:Kick(reason) end)
            task.wait(2)
            if player.Parent then
                pcall(function() game:Shutdown() end)
            end
            break
        end
    end
end)
"""


async def _fetch_roblox_profile(roblox_id: str) -> dict[str, str]:
    rid = (roblox_id or "").strip()
    if not rid or not rid.isdigit():
        return {}
    try:
        def _req_user():
            u = urllib.request.Request(
                f"https://users.roblox.com/v1/users/{rid}",
                headers={"User-Agent": "Mozilla/5.0"},
            )
            with urllib.request.urlopen(u, timeout=4) as r:
                return json.loads(r.read().decode("utf-8"))

        def _req_thumb():
            t = urllib.request.Request(
                f"https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds={rid}&size=150x150&format=Png&isCircular=false",
                headers={"User-Agent": "Mozilla/5.0"},
            )
            with urllib.request.urlopen(t, timeout=4) as r:
                return json.loads(r.read().decode("utf-8"))

        udata, tdata = await asyncio.gather(
            asyncio.to_thread(_req_user),
            asyncio.to_thread(_req_thumb),
        )
        thumb_url = ""
        rows = tdata.get("data") or []
        if rows and isinstance(rows, list):
            thumb_url = str(rows[0].get("imageUrl") or "")
        return {
            "id": rid,
            "name": str(udata.get("name") or ""),
            "display_name": str(udata.get("displayName") or ""),
            "profile_url": f"https://www.roblox.com/users/{rid}/profile",
            "avatar_url": thumb_url,
        }
    except Exception:
        return {"id": rid, "profile_url": f"https://www.roblox.com/users/{rid}/profile"}


async def _fetch_discord_profile(discord_id: str) -> dict[str, str]:
    did = (discord_id or "").strip()
    if not did or not did.isdigit():
        return {}
    try:
        user_obj = bot.get_user(int(did))
        if user_obj is None:
            user_obj = await bot.fetch_user(int(did))
        if user_obj:
            return {
                "id": did,
                "username": str(user_obj.name),
                "display_name": str(getattr(user_obj, "global_name", None) or user_obj.name),
                "mention": user_obj.mention,
                "profile_url": f"https://discord.com/users/{did}",
                "avatar_url": str(user_obj.display_avatar.url) if user_obj.display_avatar else "",
            }
    except Exception:
        pass
    return {"id": did, "mention": f"<@{did}>", "profile_url": f"https://discord.com/users/{did}"}


LAST_SEEN: Dict[str, float] = {}
PLAYER_ONLINE_SECONDS = 20


def _is_online(key: str) -> bool:
    return time.time() - LAST_SEEN.get(key, 0) <= PLAYER_ONLINE_SECONDS


class LogActionView(discord.ui.View):
    def __init__(self):
        super().__init__(timeout=None)

    async def _target(self, interaction: discord.Interaction) -> tuple[str, dict] | None:
        if not is_staff(interaction):
            await interaction.response.send_message("you do not have permission to use this.", ephemeral=True)
            return None
        info = db.get("logs", {}).get(str(interaction.message.id), {})
        key = info.get("key", "")
        entry = db["keys"].get(key)
        if not entry:
            await interaction.response.send_message("no valid key is attached to this log.", ephemeral=True)
            return None
        return key, entry

    @discord.ui.button(label="💚 open acc", style=discord.ButtonStyle.primary, custom_id="snow_log_open_acc")
    async def open_acc_btn(self, interaction: discord.Interaction, button: discord.ui.Button):
        if not is_staff(interaction):
            await interaction.response.send_message("you do not have permission to use this.", ephemeral=True)
            return

        info = db.get("logs", {}).get(str(interaction.message.id), {})
        key = info.get("key", "")
        entry = db["keys"].get(key, {}) if key else {}
        roblox_id = str(info.get("roblox_id") or entry.get("roblox_id") or "").strip()
        discord_id = str(info.get("discord_id") or entry.get("discord_id") or "").strip()
        username = str(entry.get("username") or "").strip()
        hwid = str(entry.get("hwid") or "").strip()

        await interaction.response.defer(ephemeral=True)
        rbx_prof, dc_prof = await asyncio.gather(
            _fetch_roblox_profile(roblox_id),
            _fetch_discord_profile(discord_id),
        )

        lines = []
        if rbx_prof:
            label = rbx_prof.get("display_name") or rbx_prof.get("name") or roblox_id
            handle = f" (@{rbx_prof['name']})" if rbx_prof.get("name") and rbx_prof.get("name") != label else ""
            lines.append(f"**roblox:** [{label}{handle}]({rbx_prof['profile_url']}) (`{roblox_id}`)")
        elif roblox_id.isdigit():
            lines.append(f"**roblox:** [open profile](https://www.roblox.com/users/{roblox_id}/profile) (`{roblox_id}`)")
        else:
            lines.append("**roblox:** none")

        if dc_prof:
            dc_name = dc_prof.get("display_name") or dc_prof.get("username") or discord_id
            lines.append(f"**discord:** [{dc_name}]({dc_prof['profile_url']}) ({dc_prof.get('mention', f'<@{discord_id}>')})")
        elif discord_id.isdigit():
            lines.append(f"**discord:** [open profile](https://discord.com/users/{discord_id}) (<@{discord_id}>)")
        else:
            lines.append("**discord:** none")

        if username:
            lines.append(f"**script account:** `{username}`")
        if key:
            status = "revoked" if entry.get("revoked") else ("online" if _is_online(key) else "offline")
            lines.append(f"**key:** `{key}` ({status})")
        if hwid:
            lines.append(f"**hwid:** `{hwid}`")

        emb = discord.Embed(
            title="💚 account details",
            description="\n".join(lines),
            color=GREEN_PINK_COLOR,
        )
        thumb = rbx_prof.get("avatar_url") or dc_prof.get("avatar_url") or ""
        if thumb:
            emb.set_thumbnail(url=thumb)

        link_view = discord.ui.View()
        if roblox_id.isdigit():
            link_view.add_item(
                discord.ui.Button(
                    label="💚 open roblox acc",
                    style=discord.ButtonStyle.link,
                    url=f"https://www.roblox.com/users/{roblox_id}/profile",
                )
            )
        if discord_id.isdigit():
            link_view.add_item(
                discord.ui.Button(
                    label="open discord",
                    style=discord.ButtonStyle.link,
                    url=f"https://discord.com/users/{discord_id}",
                )
            )

        await interaction.followup.send(embed=emb, view=link_view if link_view.children else None, ephemeral=True)

    @discord.ui.button(label="🩷 revoke key", style=discord.ButtonStyle.danger, custom_id="snow_log_revoke_key")
    async def revoke_key_btn(self, interaction: discord.Interaction, button: discord.ui.Button):
        target = await self._target(interaction)
        if not target:
            return
        key, entry = target
        entry["revoked"] = True
        save_db(db)
        note = " the player is online right now and will be kicked within a few seconds." if _is_online(key) else ""
        await interaction.response.send_message(f"revoked key `{key}`.{note}", ephemeral=True)

    @discord.ui.button(label="💚 kick player", style=discord.ButtonStyle.secondary, custom_id="snow_log_kick_player")
    async def kick_player_btn(self, interaction: discord.Interaction, button: discord.ui.Button):
        target = await self._target(interaction)
        if not target:
            return
        key, entry = target
        if not _is_online(key):
            await interaction.response.send_message(
                "that player isn't connected right now (no heartbeat from their script), so there's nothing to kick.",
                ephemeral=True,
            )
            return
        await interaction.response.defer(ephemeral=True)
        entry["kick_now"] = True
        save_db(db)
        for _ in range(24):
            await asyncio.sleep(0.5)
            if not entry.get("kick_now"):
                await interaction.followup.send(f"kicked the player using key `{key}`.", ephemeral=True)
                return
        entry.pop("kick_now", None)
        save_db(db)
        await interaction.followup.send("no response from the player's script. they may have just left.", ephemeral=True)


def _build_log_view(roblox_id: str = "") -> discord.ui.View:
    view = LogActionView()
    rid = (roblox_id or "").strip()
    if rid.isdigit():
        view.add_item(
            discord.ui.Button(
                label="💚 open roblox acc",
                style=discord.ButtonStyle.link,
                url=f"https://www.roblox.com/users/{rid}/profile",
            )
        )
    return view


def _clip(value: Any, limit: int = 1000) -> str:
    return str(value)[:limit]


def _clean(value: Any, limit: int = 64) -> str:
    return str(value or "").replace("`", "'").replace("\n", " ").replace("\r", " ").strip()[:limit]


_BG_TASKS: set = set()


def _spawn(coro) -> asyncio.Task:
    task = asyncio.create_task(coro)
    _BG_TASKS.add(task)
    task.add_done_callback(_BG_TASKS.discard)
    return task


def _log_channel_id() -> str:
    saved = str(db.get("log_channel_id") or "").strip()
    if saved.isdigit():
        return saved
    return LOG_CHANNEL_ID if LOG_CHANNEL_ID.isdigit() else ""


async def _build_log_embed(
    event_title: str,
    description: str,
    username: str | None = None,
    key: str | None = None,
    hwid: str | None = None,
    roblox_id: str | None = None,
    discord_id: str | None = None,
    color_rgb: tuple[int, int, int] = (255, 110, 199),
    player_name: str = "",
    display_name: str = "",
    place_id: str = "",
    job_id: str = "",
) -> Dict[str, Any]:
    rid = _clean(roblox_id, 20)
    rbx_prof, dc_prof = await asyncio.gather(
        _fetch_roblox_profile(rid),
        _fetch_discord_profile(discord_id or ""),
    )

    rbx_name = rbx_prof.get("name") or _clean(player_name, 40)
    rbx_display = rbx_prof.get("display_name") or _clean(display_name, 40)
    if rid.isdigit():
        label = rbx_display or rbx_name or rid
        handle = f" (@{rbx_name})" if rbx_name and rbx_name != label else ""
        rbx_text = f"[{label}{handle}](https://www.roblox.com/users/{rid}/profile)"
    elif rbx_name:
        rbx_text = f"`{rbx_name}`"
    else:
        rbx_text = "none (the script didn't send a roblox user)"

    dc_text = "none"
    if dc_prof:
        dc_name = dc_prof.get("display_name") or dc_prof.get("username") or dc_prof["id"]
        dc_text = f"[{dc_name}]({dc_prof['profile_url']}) ({dc_prof.get('mention', dc_prof['id'])})"

    fields = [{"name": "player", "value": _clip(rbx_text), "inline": False}]
    if rid.isdigit():
        fields.append({"name": "roblox id", "value": f"`{rid}`", "inline": True})
    if username:
        fields.append({"name": "script account", "value": f"`{_clean(username, 60)}`", "inline": True})
    if key:
        fields.append({"name": "key", "value": f"`{_clean(key, 60)}`", "inline": True})
    fields.append({"name": "discord", "value": _clip(dc_text), "inline": False})
    pid = _clean(place_id, 20)
    if pid.isdigit():
        fields.append({"name": "game", "value": f"[{pid}](https://www.roblox.com/games/{pid})", "inline": True})
    jid = _clean(job_id, 60)
    if jid:
        fields.append({"name": "server id", "value": f"`{jid}`", "inline": True})
    if hwid:
        fields.append({"name": "hwid", "value": f"`{_clean(hwid, 200)}`", "inline": False})

    embed_dict: Dict[str, Any] = {
        "title": event_title,
        "description": description,
        "color": (color_rgb[0] << 16) + (color_rgb[1] << 8) + color_rgb[2],
        "fields": fields,
    }
    thumb_url = rbx_prof.get("avatar_url") or dc_prof.get("avatar_url") or ""
    if thumb_url:
        embed_dict["thumbnail"] = {"url": thumb_url}
    return embed_dict


async def _deliver_log_embed(
    embed_dict: Dict[str, Any],
    key: str = "",
    roblox_id: str = "",
    discord_id: str = "",
) -> tuple[bool, str]:
    errors: list[str] = []
    chan_id = _log_channel_id()
    if chan_id:
        try:
            ch = bot.get_channel(int(chan_id))
            if ch is None:
                ch = await bot.fetch_channel(int(chan_id))
            msg = await ch.send(
                embed=discord.Embed.from_dict(embed_dict),
                view=_build_log_view(roblox_id),
            )
            db.setdefault("logs", {})[str(msg.id)] = {
                "key": key or "",
                "roblox_id": roblox_id or "",
                "discord_id": discord_id or "",
            }
            save_db(db)
            return True, f"sent to <#{chan_id}>"
        except discord.Forbidden:
            errors.append(f"i'm missing permissions in <#{chan_id}> (needs View Channel, Send Messages and Embed Links)")
        except discord.NotFound:
            errors.append(f"channel `{chan_id}` was not found (wrong id, or i'm not in that server)")
        except Exception as exc:
            errors.append(f"{type(exc).__name__}: {exc}")
    else:
        errors.append("no log channel is set (set LOG_CHANNEL_ID or LOG_WEBHOOK_URL)")

    if LOG_WEBHOOK_URL:
        try:
            data_bytes = json.dumps({"embeds": [embed_dict]}).encode("utf-8")

            def _post():
                req_obj = urllib.request.Request(
                    LOG_WEBHOOK_URL,
                    data=data_bytes,
                    headers={
                        "Content-Type": "application/json",
                        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
                    },
                    method="POST",
                )
                with urllib.request.urlopen(req_obj, timeout=6) as resp:
                    resp.read()

            await asyncio.to_thread(_post)
            return True, "sent through the webhook (webhook logs can't have kick/revoke buttons)"
        except Exception as exc:
            errors.append(f"webhook failed: {type(exc).__name__}: {exc}")

    return False, "; ".join(errors)


async def send_loader_log(
    event_title: str,
    description: str,
    username: str | None = None,
    key: str | None = None,
    hwid: str | None = None,
    roblox_id: str | None = None,
    discord_id: str | None = None,
    color_rgb: tuple[int, int, int] = (255, 110, 199),
    player_name: str = "",
    display_name: str = "",
    place_id: str = "",
    job_id: str = "",
) -> None:
    try:
        embed_dict = await _build_log_embed(
            event_title,
            description,
            username=username,
            key=key,
            hwid=hwid,
            roblox_id=roblox_id,
            discord_id=discord_id,
            color_rgb=color_rgb,
            player_name=player_name,
            display_name=display_name,
            place_id=place_id,
            job_id=job_id,
        )
        ok, detail = await _deliver_log_embed(
            embed_dict,
            key or "",
            roblox_id or "",
            discord_id or "",
        )
        if not ok:
            print(f"[ayesha] log NOT delivered: {detail}")
    except Exception:
        traceback.print_exc()


def log_event(*args, **kwargs) -> None:
    _spawn(send_loader_log(*args, **kwargs))


# ---------------- FASTAPI APP ----------------
app = FastAPI(title="Script Delivery & Cloud Config API")


@app.get("/")
@app.head("/")
async def health():
    return {"status": "online", "users": len(db["keys"])}


@app.post("/loader")
async def get_loader(request: Request):
    body = await request.json()
    username = str(body.get("username", "")).strip()
    key = str(body.get("key", "")).strip()
    hwid = str(body.get("hwid", "")).strip()
    roblox_id = str(body.get("user_id", "")).strip()
    variant = _normalize_variant(str(body.get("variant", "main")))
    client_info = {
        "player_name": _clean(body.get("player_name"), 40),
        "display_name": _clean(body.get("display_name"), 40),
        "place_id": _clean(body.get("place_id"), 20),
        "job_id": _clean(body.get("job_id"), 60),
    }

    if not key or key not in db["keys"]:
        log_event(
            "ayesha // invalid key attempt",
            "someone tried to run the loader with an unknown key.",
            username=username or "unknown",
            key=key or "missing",
            hwid=hwid or "none",
            roblox_id=roblox_id or "none",
            color_rgb=(255, 70, 165),
            **client_info,
        )
        return {"success": False, "reason": "Invalid key"}

    entry = db["keys"][key]
    resolved_user = username or str(entry.get("username") or entry.get("discord_tag") or "unknown")
    discord_uid = str(entry.get("discord_id") or "")

    if entry.get("revoked"):
        log_event(
            "ayesha // revoked key attempt",
            "a revoked key was used in the loader.",
            username=resolved_user,
            key=key,
            hwid=hwid or "none",
            roblox_id=roblox_id or "none",
            discord_id=discord_uid or None,
            color_rgb=(255, 70, 165),
            **client_info,
        )
        return {"success": False, "reason": "Key revoked"}

    bound_hwid = entry.get("hwid")
    if not bound_hwid:
        entry["hwid"] = hwid
        if roblox_id and not entry.get("roblox_id"):
            entry["roblox_id"] = roblox_id
        if username:
            entry["username"] = username
        save_db(db)
    elif bound_hwid != hwid:
        log_event(
            "ayesha // hwid mismatch alert",
            "script was executed on a different device/hwid than the bound device.",
            username=resolved_user,
            key=key,
            hwid=f"got: {hwid} | bound: {bound_hwid}",
            roblox_id=roblox_id or "none",
            discord_id=discord_uid or None,
            color_rgb=(80, 235, 155),
            **client_info,
        )
        return {"success": False, "reason": "HWID mismatch"}

    if variant == "mobile":
        target_payload = PAYLOAD_MOBILE_FILE
    elif variant == "skin_changer":
        target_payload = PAYLOAD_SKIN_CHANGER_FILE
    elif variant == "mobile_skin":
        target_payload = PAYLOAD_MOBILE_SKIN_CHANGER_FILE
    else:
        target_payload = PAYLOAD_MAIN_FILE
    if not target_payload.exists():
        return {"success": False, "reason": f"{target_payload.name} missing on server"}

    entry.pop("force_kick", None)
    entry.pop("kick_now", None)
    save_db(db)
    LAST_SEEN[key] = time.time()

    raw_script = _kick_watcher(key, hwid) + target_payload.read_text(encoding="utf-8")

    log_event(
        f"ayesha // {variant} script executed",
        f"user verified and loaded ayesha ({variant}) payload.",
        username=resolved_user,
        key=key,
        hwid=hwid or "none",
        roblox_id=roblox_id or "none",
        discord_id=discord_uid or None,
        color_rgb=(80, 235, 155),
        **client_info,
    )

    return {
        "success": True,
        "reason": "OK",
        "chunk": raw_script,
    }


@app.post("/heartbeat")
async def heartbeat(request: Request):
    try:
        body = await request.json()
    except Exception:
        return {"kick": False}
    key = str(body.get("key", ""))
    entry = db["keys"].get(key)
    if not entry or str(body.get("hwid", "")) != str(entry.get("hwid")):
        return {"kick": False}
    LAST_SEEN[key] = time.time()
    if entry.get("revoked"):
        return {"kick": True, "reason": "Your key was revoked by ayesha staff."}
    if entry.pop("kick_now", None):
        save_db(db)
        return {"kick": True, "reason": "You have been kicked by ayesha staff."}
    return {"kick": False}


@app.get("/config/{key}")
async def fetch_config(key: str):
    if key not in db["keys"] or db["keys"][key].get("revoked"):
        raise HTTPException(status_code=403, detail="Unauthorized key.")
    discord_id = str(db["keys"][key]["discord_id"])
    return {"ok": True, "config": db["configs"].get(discord_id, {})}


@app.post("/config/{key}")
async def update_config(key: str, request: Request):
    if key not in db["keys"] or db["keys"][key].get("revoked"):
        raise HTTPException(status_code=403, detail="Unauthorized key.")
    body = await request.json()
    config_data = body.get("config")
    if not isinstance(config_data, dict):
        raise HTTPException(status_code=400, detail="Invalid config format.")
    discord_id = str(db["keys"][key]["discord_id"])
    db["configs"][discord_id] = config_data
    save_db(db)
    return {"ok": True, "saved_for": discord_id}


# ---------------- DISCORD BOT ----------------
# ---------------- FONTS ----------------
_SMALL_CAPS = str.maketrans("abcdefghijklmnopqrstuvwxyz", "ᴀʙᴄᴅᴇꜰɢʜɪᴊᴋʟᴍɴᴏᴘǫʀꜱᴛᴜᴠᴡxʏᴢ")
_FULLWIDTH = str.maketrans(
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ",
    "ａｂｃｄｅｆｇｈｉｊｋｌｍｎｏｐｑｒｓｔｕｖｗｘｙｚＡＢＣＤＥＦＧＨＩＪＫＬＭＮＯＰＱＲＳＴＵＶＷＸＹＺ",
)
_MATH_ITALIC = str.maketrans(
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ",
    "𝑎𝑏𝑐𝑑𝑒𝑓𝑔ℎ𝑖𝑗𝑘𝑙𝑚𝑛𝑜𝑝𝑞𝑟𝑠𝑡𝑢𝑣𝑤𝑥𝑦𝑧𝐴𝐵𝐶𝐷𝐸𝐹𝐺𝐻𝐼𝐽𝐾𝐿𝑀𝑁𝑂𝑃𝑄𝑅𝑆𝑇ＵＶＷＸＹＺ",
)
_MATH_BOLD = str.maketrans(
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ",
    "𝐚𝐛𝐜𝐝𝐞𝐟𝐠𝐡𝐢𝐣𝐤𝐥𝐦𝐧𝐨𝐩𝐪𝐫𝐬𝐭𝐮𝐯𝐰𝐱𝐲𝐳𝐀𝐁𝐂𝐃𝐄𝐅𝐆𝐇𝐈𝐉𝐊𝐋ＭＮＯＰ𝐐ＲＳＴＵＶＷＸＹＺ",
)
_KEEP = re.compile(r"(```.*?```|`[^`]*`|<[^>]*>|https?://[^\s)]+|\{\w+\}|(?<!\S)/\w+|@\w+|\S*\d\S*)", re.S)


def apply_font(text: str, style: str = "smallcaps") -> str:
    if not isinstance(text, str) or not text:
        return text
    s = (style or "smallcaps").strip().lower()
    if s == "plain":
        return text
    if s == "vaporwave":
        return text.translate(_FULLWIDTH)
    if s == "italic":
        return text.translate(_MATH_ITALIC)
    if s == "bold":
        return text.translate(_MATH_BOLD)
    return text.translate(_SMALL_CAPS)


def fancy(text, style: str = "smallcaps"):
    if not isinstance(text, str):
        return text
    parts = _KEEP.split(text)
    return "".join(part if i % 2 else apply_font(part, style) for i, part in enumerate(parts))


def _cute_font(text: str) -> str:
    return apply_font(text, "vaporwave")


_embed_to_dict = discord.Embed.to_dict


def _fancy_embed_to_dict(self):
    data = copy.deepcopy(_embed_to_dict(self))
    for k in ("title", "description"):
        if k in data:
            data[k] = fancy(data[k])
    for field in data.get("fields", []):
        field["name"] = fancy(field["name"])
    if "footer" in data:
        data["footer"]["text"] = fancy(data["footer"].get("text"))
    return data


discord.Embed.to_dict = _fancy_embed_to_dict

_button_to_dict = discord.ui.Button.to_component_dict


def _fancy_button_to_dict(self):
    data = dict(_button_to_dict(self))
    if data.get("label"):
        data["label"] = fancy(data["label"])
    return data


discord.ui.Button.to_component_dict = _fancy_button_to_dict


def _fancy_sender(original):
    async def send(self, content=None, *args, **kwargs):
        return await original(self, fancy(content), *args, **kwargs)
    return send


discord.abc.Messageable.send = _fancy_sender(discord.abc.Messageable.send)
discord.InteractionResponse.send_message = _fancy_sender(discord.InteractionResponse.send_message)
discord.Webhook.send = _fancy_sender(discord.Webhook.send)


class ScriptBot(discord.Client):
    def __init__(self):
        intents = discord.Intents.default()
        intents.message_content = True
        intents.guilds = True
        intents.members = True
        super().__init__(intents=intents)
        self.tree = app_commands.CommandTree(self)

    async def setup_hook(self):
        self.add_view(MainPanelView())
        self.add_view(SkinPanelView())
        self.add_view(SnowCategoryMenuView(variant="main"))
        self.add_view(SnowCategoryMenuView(variant="mobile"))
        self.add_view(SnowCategoryMenuView(variant="skin_changer"))
        self.add_view(SnowCategoryMenuView(variant="mobile_skin"))
        self.add_view(LogActionView())
        await self.tree.sync()


bot = ScriptBot()


def _sync_access_from_db() -> None:
    global OWNER_IDS, OWNER_ROLE_IDS, PANEL_ROLE_IDS, MOBILE_ROLE_IDS, SKIN_CHANGER_ROLE_IDS, MOBILE_SKIN_CHANGER_ROLE_IDS
    saved = db.get("access")
    if not isinstance(saved, dict):
        return
    if "owner_ids" in saved:
        OWNER_IDS = {str(x).strip() for x in saved.get("owner_ids", []) if str(x).strip()}
    if "owner_role_ids" in saved:
        OWNER_ROLE_IDS = {str(x).strip() for x in saved.get("owner_role_ids", []) if str(x).strip()}
    if "panel_role_ids" in saved:
        PANEL_ROLE_IDS = {str(x).strip() for x in saved.get("panel_role_ids", []) if str(x).strip()}
    if "mobile_role_ids" in saved:
        MOBILE_ROLE_IDS = {str(x).strip() for x in saved.get("mobile_role_ids", []) if str(x).strip()}
    if "skin_changer_role_ids" in saved:
        SKIN_CHANGER_ROLE_IDS = {str(x).strip() for x in saved.get("skin_changer_role_ids", []) if str(x).strip()}
    if "mobile_skin_role_ids" in saved:
        MOBILE_SKIN_CHANGER_ROLE_IDS = {str(x).strip() for x in saved.get("mobile_skin_role_ids", []) if str(x).strip()}


def _save_access_to_db() -> None:
    db["access"] = {
        "owner_ids": sorted(OWNER_IDS),
        "owner_role_ids": sorted(OWNER_ROLE_IDS),
        "panel_role_ids": sorted(PANEL_ROLE_IDS),
        "mobile_role_ids": sorted(MOBILE_ROLE_IDS),
        "skin_changer_role_ids": sorted(SKIN_CHANGER_ROLE_IDS),
        "mobile_skin_role_ids": sorted(MOBILE_SKIN_CHANGER_ROLE_IDS),
    }
    save_db(db)


_sync_access_from_db()


def has_owner_access(user: discord.abc.User) -> bool:
    if str(user.id) in OWNER_IDS:
        return True
    if isinstance(user, discord.Member):
        if user.guild and user.guild.owner_id == user.id:
            return True
        return any(str(r.id) in OWNER_ROLE_IDS for r in user.roles)
    return False


def _user_has_any_role(user: discord.abc.User, role_ids: set[str]) -> bool:
    if not role_ids or not isinstance(user, discord.Member):
        return False
    return any(str(r.id) in role_ids for r in user.roles)


def _normalize_variant(variant: str | None) -> str:
    v = (variant or "main").strip().lower().replace(" ", "_").replace("-", "_")
    if v in ("mobile", "mobile_main"):
        return "mobile"
    if v in ("skin_changer", "skin"):
        return "skin_changer"
    if v in ("mobile_skin", "mobile_skin_changer", "mobileskin"):
        return "mobile_skin"
    return "main"


def has_variant_access(user: discord.abc.User, variant: str = "main") -> bool:
    if has_owner_access(user):
        return True
    v = _normalize_variant(variant)
    if v == "main":
        target_roles = PANEL_ROLE_IDS
    elif v == "mobile":
        target_roles = MOBILE_ROLE_IDS
    elif v == "skin_changer":
        target_roles = SKIN_CHANGER_ROLE_IDS
    elif v == "mobile_skin":
        target_roles = MOBILE_SKIN_CHANGER_ROLE_IDS
    else:
        target_roles = PANEL_ROLE_IDS

    if not target_roles:
        return False
    return _user_has_any_role(user, target_roles)


def is_staff(interaction: discord.Interaction) -> bool:
    if has_owner_access(interaction.user):
        return True
    perms = getattr(interaction.user, "guild_permissions", None)
    if perms and perms.administrator:
        return True
    return False


# ---------------- PANEL UI (BUTTONS + MODAL) ----------------
def _fmt_bracket_ids(raw_or_set: set[str] | str | None, mention_role: bool = False) -> str:
    if isinstance(raw_or_set, str):
        items = [x.strip() for x in raw_or_set.split(",") if x.strip()]
    elif isinstance(raw_or_set, set):
        items = sorted(x.strip() for x in raw_or_set if x.strip())
    else:
        items = []
    if not items:
        return "[                               ]"
    if mention_role:
        return "[ " + ", ".join(f"<@&{rid}> (`{rid}`)" for rid in items) + " ]"
    return "[ " + ", ".join(f"<@{uid}> (`{uid}`)" for uid in items) + " ]"


def build_main_panel_embed() -> discord.Embed:
    embed = discord.Embed(
        description=(
            "꧁⎝ 𓆩༺✧༻𓆪 ⎠꧂\n"
            "- ꒰১ ໒꒱ 𝐰𝐞𝐥𝐜𝐨𝐦𝐞 𝐭𝐨 𝐚𝐲𝐞𝐬𝐡𝐚 // 𝐠𝐥𝐢𝐧𝐝𝐚 𝐩𝐚𝐧𝐞𝐥\n"
            "-   ⋆˚࿔  popular & bubbly ~ main + mobile main below 🫧🩷\n"
            "- 🩷 register  ˖  🎀 get key  ˖  🌸 get script  ˖  💗 reset hwid\n\n"
            "⊹₊˚‧︵‿₊୨୧₊‿︵‧˚₊⊹"
        ),
        color=GLINDA_PINK_COLOR,
    )
    embed.set_image(url=GLINDA_GIF_URL)
    return embed


def build_skin_panel_embed() -> discord.Embed:
    embed = discord.Embed(
        description=(
            "꧁⎝ 𓆩༺✧༻𓆪 ⎠꧂\n"
            "- ꒰১ ໒꒱ 𝐰𝐞𝐥𝐜𝐨𝐦𝐞 𝐭𝐨 𝐚𝐲𝐞𝐬𝐡𝐚 // 𝐞𝐥𝐩𝐡𝐚𝐛𝐚 𝐩𝐚𝐧𝐞𝐥\n"
            "-   ⋆˚࿔  defying gravity ~ skin changer + mobile skin below 🖤💚\n"
            "- 💚 register  ˖  🪄 get key  ˖  🌿 get script  ˖  🖤 reset hwid\n\n"
            "⊹₊˚‧︵‿₊୨୧₊‿︵‧˚₊⊹"
        ),
        color=ELPHABA_GREEN_COLOR,
    )
    embed.set_image(url=ELPHABA_GIF_URL)
    return embed


def build_category_menu_embed(variant: str = "main") -> discord.Embed:
    v = _normalize_variant(variant)
    is_elphaba = v in ("skin_changer", "mobile_skin")
    label_map = {
        "mobile": "glinda // mobile main",
        "skin_changer": "elphaba // skin changer",
        "mobile_skin": "elphaba // mobile skin",
        "main": "glinda // main",
    }
    label = label_map[v]
    accent = "💚" if is_elphaba else "🩷"
    spark = "🪄" if is_elphaba else "🎀"
    color = ELPHABA_DARK_COLOR if is_elphaba else GLINDA_SOFT_COLOR
    thumb = ELPHABA_GIF_URL if is_elphaba else GLINDA_GIF_URL

    embed = discord.Embed(
        title=f"₊˚ʚ {accent} {_cute_font('ayesha')} // {_cute_font(label)} {spark} ɞ˚₊",
        description=(
            f"{accent} *{_cute_font(label + ' menu')}* {spark} ‧₊˚ ⋅\n"
            f"╭─────────── ⋆ {accent} ⋆ ───────────╮\n"
            "│ manage your account, key, script, or hwid below \n"
            f"╰─────────── ⋆ {accent} ⋆ ───────────╯"
        ),
        color=color,
    )
    embed.set_thumbnail(url=thumb)
    embed.add_field(name=f"{accent} ₊˚ {_cute_font('register')} ˚₊", value="╰─ create your account and get your `AYESHA-...` key.", inline=False)
    embed.add_field(name=f"{spark} ₊˚ {_cute_font('get key')} ˚₊", value="╰─ verify your login to view your key.", inline=False)
    embed.add_field(name=f"✨ ₊˚ {_cute_font('get script')} ˚₊", value=f"╰─ verify your login & key for **{label}**.", inline=False)
    embed.add_field(name=f"🖤 ₊˚ {_cute_font('reset hwid')} ˚₊", value="╰─ reset your bound hwid for a new device.", inline=False)
    embed.set_footer(text=f"{accent} {_cute_font('ayesha')} ~ {label} {spark}")
    return embed


def _find_user_by_username(username: str) -> tuple[str | None, dict | None]:
    target = username.strip().lower()
    for uid, udata in db.get("users", {}).items():
        if str(udata.get("username", "")).strip().lower() == target:
            return str(uid), udata
    return None, None


def _issue_key_for_user(discord_user: discord.abc.User, username: str) -> str:
    uid = str(discord_user.id)
    for k, entry in db["keys"].items():
        if entry.get("discord_id") == uid and not entry.get("revoked"):
            entry["username"] = username
            save_db(db)
            return k
    new_key = "AYESHA-" + secrets.token_hex(8).upper()
    db["keys"][new_key] = {
        "discord_id": uid,
        "discord_tag": str(discord_user),
        "username": username,
        "hwid": None,
        "roblox_id": None,
        "revoked": False,
    }
    save_db(db)
    return new_key


def _build_loader_snippet(key: str, username: str = "user", variant: str = "main") -> str:
    v_clean = _normalize_variant(variant)
    return (
        f'-- ayesha ({v_clean}) loader\n'
        f'local USERNAME = "{username}"\n'
        f'local KEY = "{key}"\n'
        f'local VARIANT = "{v_clean}"\n'
        'local HWID = (gethwid and tostring(gethwid())) or tostring(game:GetService("RbxAnalyticsService"):GetClientId())\n'
        'local HttpService = game:GetService("HttpService")\n'
        'local LP = game:GetService("Players").LocalPlayer\n\n'
        'local ok, response = pcall(function()\n'
        '    local request = request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request) or http_request\n'
        '    if not request then error("Executor does not support HTTP requests.") end\n'
        '    return request({\n'
        f'        Url = "{PUBLIC_BASE_URL}/loader",\n'
        '        Method = "POST",\n'
        '        Headers = { ["Content-Type"] = "application/json" },\n'
        '        Body = HttpService:JSONEncode({ username = USERNAME, key = KEY, hwid = HWID, variant = VARIANT, user_id = tostring(LP.UserId), player_name = LP.Name, display_name = LP.DisplayName, place_id = tostring(game.PlaceId), job_id = tostring(game.JobId) })\n'
        '    })\n'
        'end)\n\n'
        'if not ok then error("[ayesha] Could not reach server: " .. tostring(response)) end\n\n'
        'local data = HttpService:JSONDecode(response.Body)\n'
        'if not data.success then\n'
        '    if data.reason == "HWID mismatch" then\n'
        '        game:GetService("Players").LocalPlayer:Kick("Wrong device detected. Join https://discord.gg/EYS66HK3M to reset your HWID in the panel.")\n'
        '    elseif data.reason == "Kicked by staff" then\n'
        '        game:GetService("Players").LocalPlayer:Kick("You have been kicked by ayesha staff.")\n'
        '    end\n'
        '    error("[ayesha] " .. (data.reason or "Unknown error"))\n'
        'end\n\n'
        'loadstring(data.chunk)()\n'
    )


class RegisterModal(discord.ui.Modal, title="register account"):
    username_input = discord.ui.TextInput(label="username", placeholder="pick a username", required=True, min_length=2, max_length=40)
    password_input = discord.ui.TextInput(label="password", placeholder="pick a password", required=True, min_length=3, max_length=80)

    async def on_submit(self, interaction: discord.Interaction):
        uname = self.username_input.value.strip()
        pwd = self.password_input.value
        existing_uid, _ = _find_user_by_username(uname)
        if existing_uid and existing_uid != str(interaction.user.id):
            await interaction.response.send_message(f"username `{uname}` is already taken.", ephemeral=True)
            return
        pw_hash, salt = _hash_password(pwd)
        uid = str(interaction.user.id)
        key = _issue_key_for_user(interaction.user, uname)
        db["users"][uid] = {"username": uname, "password_hash": pw_hash, "salt": salt, "key": key}
        save_db(db)
        await interaction.response.send_message(f"registered `{uname}` ~ here is your key:\n`{key}`", ephemeral=True)


class GetKeyAuthModal(discord.ui.Modal, title="get key // verify login"):
    username_input = discord.ui.TextInput(label="username", placeholder="enter your username", required=True, max_length=40)
    password_input = discord.ui.TextInput(label="password", placeholder="enter your password", required=True, max_length=80)

    async def on_submit(self, interaction: discord.Interaction):
        uname = self.username_input.value.strip()
        pwd = self.password_input.value
        uid, udata = _find_user_by_username(uname)
        if not udata or not _verify_password(pwd, udata.get("password_hash", ""), udata.get("salt", "")):
            await interaction.response.send_message("invalid username or password.", ephemeral=True)
            return
        key = _issue_key_for_user(interaction.user, uname)
        udata["key"] = key
        db["users"][uid] = udata
        save_db(db)
        await interaction.response.send_message(f"verified `{uname}` ~ your key:\n`{key}`", ephemeral=True)


class GetScriptAuthModal(discord.ui.Modal):
    username_input = discord.ui.TextInput(label="username", placeholder="enter your username", required=True, max_length=40)
    password_input = discord.ui.TextInput(label="password", placeholder="enter your password", required=True, max_length=80)
    key_input = discord.ui.TextInput(label="key", placeholder="enter your AYESHA-... key", required=True, max_length=64)

    def __init__(self, variant: str = "main"):
        self.variant = _normalize_variant(variant)
        title_map = {
            "mobile": "get mobile script // verify",
            "skin_changer": "get skin changer script // verify",
            "mobile_skin": "get mobile skin script // verify",
            "main": "get script // verify",
        }
        super().__init__(title=title_map[self.variant])

    async def on_submit(self, interaction: discord.Interaction):
        uname = self.username_input.value.strip()
        pwd = self.password_input.value
        submitted_key = self.key_input.value.strip()
        uid, udata = _find_user_by_username(uname)
        if not udata or not _verify_password(pwd, udata.get("password_hash", ""), udata.get("salt", "")):
            await interaction.response.send_message("invalid username or password.", ephemeral=True)
            return
        key_entry = db["keys"].get(submitted_key)
        if not key_entry or key_entry.get("revoked"):
            await interaction.response.send_message("invalid or revoked key.", ephemeral=True)
            return
        if str(key_entry.get("discord_id")) != str(uid):
            await interaction.response.send_message("this key does not belong to that account.", ephemeral=True)
            return
        if not PUBLIC_BASE_URL:
            await interaction.response.send_message("server `PUBLIC_BASE_URL` is not set yet.", ephemeral=True)
            return
        label_map = {
            "mobile": "mobile main",
            "skin_changer": "skin changer",
            "mobile_skin": "mobile skin",
            "main": "main",
        }
        snippet = _build_loader_snippet(submitted_key, uname, variant=self.variant)
        await interaction.response.send_message(
            f"verified `{uname}` and key `{submitted_key}` ~ your **{label_map[self.variant]}** loader script:\n```lua\n{snippet}\n```",
            ephemeral=True,
        )


HWID_RESET_COOLDOWN_SECONDS = 7 * 24 * 60 * 60


def _format_cooldown_remaining(seconds_left: float) -> str:
    rem = max(1, int(seconds_left))
    days, rem = divmod(rem, 86400)
    hours, rem = divmod(rem, 3600)
    minutes, seconds = divmod(rem, 60)
    parts = []
    if days:
        parts.append(f"{days}d")
    if hours:
        parts.append(f"{hours}h")
    if minutes:
        parts.append(f"{minutes}m")
    if not parts:
        parts.append(f"{seconds}s")
    return " ".join(parts)


class ResetHwidAuthModal(discord.ui.Modal, title="reset hwid // verify login"):
    username_input = discord.ui.TextInput(label="username", placeholder="enter your username", required=True, max_length=40)
    password_input = discord.ui.TextInput(label="password", placeholder="enter your password", required=True, max_length=80)

    async def on_submit(self, interaction: discord.Interaction):
        uname = self.username_input.value.strip()
        pwd = self.password_input.value
        uid, udata = _find_user_by_username(uname)
        if not udata or not _verify_password(pwd, udata.get("password_hash", ""), udata.get("salt", "")):
            await interaction.response.send_message("invalid username or password.", ephemeral=True)
            return

        requester_is_owner_or_staff = has_owner_access(interaction.user) or is_staff(interaction)
        if str(uid) != str(interaction.user.id) and not requester_is_owner_or_staff:
            await interaction.response.send_message("this account belongs to a different discord user.", ephemeral=True)
            return

        now_ts = time.time()
        last_reset_ts = float(udata.get("last_hwid_reset_at") or 0)
        if not requester_is_owner_or_staff and last_reset_ts > 0:
            elapsed = now_ts - last_reset_ts
            if elapsed < HWID_RESET_COOLDOWN_SECONDS:
                remaining_str = _format_cooldown_remaining(HWID_RESET_COOLDOWN_SECONDS - elapsed)
                await interaction.response.send_message(
                    f"buyers can only reset hwid once every 1 week. try again in **{remaining_str}**.",
                    ephemeral=True,
                )
                return

        updated = 0
        for _, entry in db["keys"].items():
            if str(entry.get("discord_id")) == str(uid) and not entry.get("revoked"):
                entry["hwid"] = None
                updated += 1
        if updated == 0:
            await interaction.response.send_message("no active key found yet.", ephemeral=True)
            return
        if not requester_is_owner_or_staff:
            udata["last_hwid_reset_at"] = now_ts
            db["users"][uid] = udata
        save_db(db)
        await interaction.response.send_message(
            f"reset hwid for `{uname}` across **{updated}** active key(s).",
            ephemeral=True,
        )


class SnowCategoryMenuView(discord.ui.View):
    def __init__(self, variant: str = "main"):
        super().__init__(timeout=None)
        self.variant = _normalize_variant(variant)
        prefix_map = {
            "mobile": "snow_menu_mobile",
            "skin_changer": "snow_menu_skin_changer",
            "mobile_skin": "snow_menu_mobile_skin",
            "main": "snow_menu_main",
        }
        prefix = prefix_map[self.variant]
        is_elphaba = self.variant in ("skin_changer", "mobile_skin")
        style = discord.ButtonStyle.success if is_elphaba else discord.ButtonStyle.secondary

        buttons = (
            (("💚 register" if is_elphaba else "🩷 register"), "register", self._on_register),
            (("🪄 get key" if is_elphaba else "🎀 get key"), "get_key", self._on_get_key),
            (("🌿 get script" if is_elphaba else "🌸 get script"), "get_script", self._on_get_script),
            (("🖤 reset hwid" if is_elphaba else "💗 reset hwid"), "reset_hwid", self._on_reset_hwid),
        )
        for label, suffix, cb in buttons:
            btn = discord.ui.Button(label=label, style=style, custom_id=f"{prefix}_{suffix}")
            btn.callback = cb
            self.add_item(btn)

    async def _ensure_allowed(self, interaction: discord.Interaction) -> bool:
        if not has_variant_access(interaction.user, self.variant):
            await interaction.response.send_message("you do not have permission to use this.", ephemeral=True)
            return False
        return True

    async def _on_register(self, interaction: discord.Interaction):
        if await self._ensure_allowed(interaction):
            await interaction.response.send_modal(RegisterModal())

    async def _on_get_key(self, interaction: discord.Interaction):
        if await self._ensure_allowed(interaction):
            await interaction.response.send_modal(GetKeyAuthModal())

    async def _on_get_script(self, interaction: discord.Interaction):
        if await self._ensure_allowed(interaction):
            await interaction.response.send_modal(GetScriptAuthModal(variant=self.variant))

    async def _on_reset_hwid(self, interaction: discord.Interaction):
        if await self._ensure_allowed(interaction):
            await interaction.response.send_modal(ResetHwidAuthModal())


class MainPanelView(discord.ui.View):
    def __init__(self):
        super().__init__(timeout=None)

    async def _ensure_variant_allowed(self, interaction: discord.Interaction, variant: str) -> bool:
        if not has_variant_access(interaction.user, variant):
            await interaction.response.send_message("you do not have permission to use this.", ephemeral=True)
            return False
        return True

    @discord.ui.button(label="🩷 glinda main", style=discord.ButtonStyle.secondary, custom_id="ayesha_panel_cat_main")
    async def main_cat_btn(self, interaction: discord.Interaction, button: discord.ui.Button):
        if await self._ensure_variant_allowed(interaction, "main"):
            await interaction.response.send_message(
                embed=build_category_menu_embed("main"),
                view=SnowCategoryMenuView("main"),
                ephemeral=True,
            )

    @discord.ui.button(label="🎀 glinda mobile", style=discord.ButtonStyle.secondary, custom_id="ayesha_panel_cat_mobile_main")
    async def mobile_main_cat_btn(self, interaction: discord.Interaction, button: discord.ui.Button):
        if await self._ensure_variant_allowed(interaction, "mobile"):
            await interaction.response.send_message(
                embed=build_category_menu_embed("mobile"),
                view=SnowCategoryMenuView("mobile"),
                ephemeral=True,
            )


class SkinPanelView(discord.ui.View):
    def __init__(self):
        super().__init__(timeout=None)

    async def _ensure_variant_allowed(self, interaction: discord.Interaction, variant: str) -> bool:
        if not has_variant_access(interaction.user, variant):
            await interaction.response.send_message("you do not have permission to use this.", ephemeral=True)
            return False
        return True

    @discord.ui.button(label="💚 elphaba skins", style=discord.ButtonStyle.success, custom_id="ayesha_panel_cat_skin_changer")
    async def skin_changer_cat_btn(self, interaction: discord.Interaction, button: discord.ui.Button):
        if await self._ensure_variant_allowed(interaction, "skin_changer"):
            await interaction.response.send_message(
                embed=build_category_menu_embed("skin_changer"),
                view=SnowCategoryMenuView("skin_changer"),
                ephemeral=True,
            )

    @discord.ui.button(label="🪄 elphaba mobile", style=discord.ButtonStyle.success, custom_id="ayesha_panel_cat_mobile_skin")
    async def mobile_skin_cat_btn(self, interaction: discord.Interaction, button: discord.ui.Button):
        if await self._ensure_variant_allowed(interaction, "mobile_skin"):
            await interaction.response.send_message(
                embed=build_category_menu_embed("mobile_skin"),
                view=SnowCategoryMenuView("mobile_skin"),
                ephemeral=True,
            )


VIDEO_EXTS = (".mp4", ".mov", ".webm", ".mkv", ".m4v")


def _check_video(video: discord.Attachment, guild: discord.Guild | None) -> str | None:
    name = (video.filename or "").lower()
    ctype = (video.content_type or "").lower()
    if not (ctype.startswith("video/") or name.endswith(VIDEO_EXTS)):
        return "that file isn't a video. use .mp4, .mov, .webm, .mkv, or .m4v."
    limit = getattr(guild, "filesize_limit", None) or 10 * 1024 * 1024
    if video.size > limit:
        return (
            f"that video is **{video.size / 1048576:.1f} MB** but this server only allows "
            f"**{limit / 1048576:.0f} MB** uploads."
        )
    return None


async def _post_with_video(
    interaction: discord.Interaction,
    video: discord.Attachment,
    embed: discord.Embed,
    view: discord.ui.View | None = None,
    content: str | None = None,
    target_channel: discord.abc.Messageable | None = None,
    defer_interaction: bool = True,
) -> discord.Message:
    if defer_interaction and not interaction.response.is_done():
        await interaction.response.defer(ephemeral=True)

    channel = target_channel or interaction.channel
    if not isinstance(channel, (discord.TextChannel, discord.Thread)):
        raise RuntimeError("target channel is not a text channel")

    if interaction.guild and interaction.guild.me:
        perms = channel.permissions_for(interaction.guild.me)
        if not (perms.send_messages and perms.attach_files and perms.embed_links):
            raise RuntimeError("missing Send Messages, Attach Files, or Embed Links in target channel")

    file = await video.to_file(use_cached=True)
    kwargs: Dict[str, Any] = {"content": content, "embed": embed, "file": file}
    if view is not None:
        kwargs["view"] = view
    return await channel.send(**kwargs)


def _parse_id_tokens(raw: str | None) -> set[str]:
    if not raw:
        return set()
    cleaned = raw.replace("<@&", "").replace("<@", "").replace(">", "").replace(",", " ")
    return {tok.strip() for tok in cleaned.split() if tok.strip().isdigit()}


def _resolve_role_ids(raw: str | None, guild: discord.Guild | None) -> set[str]:
    parsed = _parse_id_tokens(raw)
    if parsed or not raw or not guild:
        return parsed
    for token in raw.replace(",", " ").split():
        t = token.strip().lower()
        if not t:
            continue
        for r in guild.roles:
            if r.name.lower() == t:
                parsed.add(str(r.id))
    return parsed


@bot.tree.command(name="mainpanel", description="post the ayesha glinda main script panel (main + mobile main)")
@app_commands.describe(
    main_script_access="role id(s), mention(s), or role name(s) for main script",
    mobile_access="role id(s), mention(s), or role name(s) for mobile main script",
    owner_id="owner user id(s) or mention(s)",
    owner_role="owner role id(s), mention(s), or role name(s)",
    video="optional video file to post with the panel",
)
async def mainpanel_cmd(
    interaction: discord.Interaction,
    main_script_access: str | None = None,
    mobile_access: str | None = None,
    owner_id: str | None = None,
    owner_role: str | None = None,
    video: discord.Attachment | None = None,
):
    if not is_staff(interaction):
        await interaction.response.send_message("you do not have permission to use this.", ephemeral=True)
        return
    if video is not None:
        video_err = _check_video(video, interaction.guild)
        if video_err:
            await interaction.response.send_message(video_err, ephemeral=True)
            return

    global OWNER_IDS, OWNER_ROLE_IDS, PANEL_ROLE_IDS, MOBILE_ROLE_IDS
    if owner_id is not None:
        OWNER_IDS = _parse_id_tokens(owner_id)
    if owner_role is not None:
        OWNER_ROLE_IDS = _resolve_role_ids(owner_role, interaction.guild)
    if main_script_access is not None:
        PANEL_ROLE_IDS = _resolve_role_ids(main_script_access, interaction.guild)
    if mobile_access is not None:
        MOBILE_ROLE_IDS = _resolve_role_ids(mobile_access, interaction.guild)
    _save_access_to_db()

    if video is not None:
        try:
            await _post_with_video(interaction, video, build_main_panel_embed(), MainPanelView())
        except Exception as exc:
            traceback.print_exc()
            await interaction.followup.send(f"couldn't post the main panel with the video: `{type(exc).__name__}: {exc}`", ephemeral=True)
            return
        await interaction.followup.send("glinda main panel posted with your video.", ephemeral=True)
        return

    await interaction.response.send_message(embed=build_main_panel_embed(), view=MainPanelView())


@bot.tree.command(name="skinpanel", description="post the ayesha elphaba skin changer panel (skin changer + mobile skin)")
@app_commands.describe(
    skin_access="role id(s), mention(s), or role name(s) for skin changer",
    mobile_skin_access="role id(s), mention(s), or role name(s) for mobile skin changer",
    owner_id="owner user id(s) or mention(s)",
    owner_role="owner role id(s), mention(s), or role name(s)",
    video="optional video file to post with the panel",
)
async def skinpanel_cmd(
    interaction: discord.Interaction,
    skin_access: str | None = None,
    mobile_skin_access: str | None = None,
    owner_id: str | None = None,
    owner_role: str | None = None,
    video: discord.Attachment | None = None,
):
    if not is_staff(interaction):
        await interaction.response.send_message("you do not have permission to use this.", ephemeral=True)
        return
    if video is not None:
        video_err = _check_video(video, interaction.guild)
        if video_err:
            await interaction.response.send_message(video_err, ephemeral=True)
            return

    global OWNER_IDS, OWNER_ROLE_IDS, SKIN_CHANGER_ROLE_IDS, MOBILE_SKIN_CHANGER_ROLE_IDS
    if owner_id is not None:
        OWNER_IDS = _parse_id_tokens(owner_id)
    if owner_role is not None:
        OWNER_ROLE_IDS = _resolve_role_ids(owner_role, interaction.guild)
    if skin_access is not None:
        SKIN_CHANGER_ROLE_IDS = _resolve_role_ids(skin_access, interaction.guild)
    if mobile_skin_access is not None:
        MOBILE_SKIN_CHANGER_ROLE_IDS = _resolve_role_ids(mobile_skin_access, interaction.guild)
    _save_access_to_db()

    if video is not None:
        try:
            await _post_with_video(interaction, video, build_skin_panel_embed(), SkinPanelView())
        except Exception as exc:
            traceback.print_exc()
            await interaction.followup.send(f"couldn't post the skin panel with the video: `{type(exc).__name__}: {exc}`", ephemeral=True)
            return
        await interaction.followup.send("elphaba skin changer panel posted with your video.", ephemeral=True)
        return

    await interaction.response.send_message(embed=build_skin_panel_embed(), view=SkinPanelView())


@bot.tree.command(name="setmainaccess", description="configure access roles for the glinda main panel")
async def setmainaccess_cmd(
    interaction: discord.Interaction,
    main_role_ids: str | None = None,
    mobile_role_ids: str | None = None,
    owner_ids: str | None = None,
    owner_role_ids: str | None = None,
):
    if not is_staff(interaction):
        await interaction.response.send_message("only an owner or server administrator can change panel access.", ephemeral=True)
        return
    global OWNER_IDS, PANEL_ROLE_IDS, MOBILE_ROLE_IDS, OWNER_ROLE_IDS
    if owner_ids is not None:
        OWNER_IDS = _parse_id_tokens(owner_ids)
    if main_role_ids is not None:
        PANEL_ROLE_IDS = _parse_id_tokens(main_role_ids)
    if mobile_role_ids is not None:
        MOBILE_ROLE_IDS = _parse_id_tokens(mobile_role_ids)
    if owner_role_ids is not None:
        OWNER_ROLE_IDS = _parse_id_tokens(owner_role_ids)
    _save_access_to_db()
    await interaction.response.send_message(
        (
            "updated glinda main panel access ~\n"
            f"owner id {_fmt_bracket_ids(OWNER_IDS, mention_role=False)}\n"
            f"main role id {_fmt_bracket_ids(PANEL_ROLE_IDS, mention_role=True)}\n"
            f"mobile role id {_fmt_bracket_ids(MOBILE_ROLE_IDS, mention_role=True)}\n"
            f"owner role {_fmt_bracket_ids(OWNER_ROLE_IDS, mention_role=True)}"
        ),
        ephemeral=True,
    )


@bot.tree.command(name="setskinaccess", description="configure access roles for the elphaba skin changer panel")
async def setskinaccess_cmd(
    interaction: discord.Interaction,
    skin_changer_role_ids: str | None = None,
    mobile_skin_role_ids: str | None = None,
    owner_ids: str | None = None,
    owner_role_ids: str | None = None,
):
    if not is_staff(interaction):
        await interaction.response.send_message("only an owner or server administrator can change panel access.", ephemeral=True)
        return
    global OWNER_IDS, SKIN_CHANGER_ROLE_IDS, MOBILE_SKIN_CHANGER_ROLE_IDS, OWNER_ROLE_IDS
    if owner_ids is not None:
        OWNER_IDS = _parse_id_tokens(owner_ids)
    if skin_changer_role_ids is not None:
        SKIN_CHANGER_ROLE_IDS = _parse_id_tokens(skin_changer_role_ids)
    if mobile_skin_role_ids is not None:
        MOBILE_SKIN_CHANGER_ROLE_IDS = _parse_id_tokens(mobile_skin_role_ids)
    if owner_role_ids is not None:
        OWNER_ROLE_IDS = _parse_id_tokens(owner_role_ids)
    _save_access_to_db()
    await interaction.response.send_message(
        (
            "updated elphaba skin panel access ~\n"
            f"owner id {_fmt_bracket_ids(OWNER_IDS, mention_role=False)}\n"
            f"skin changer role id {_fmt_bracket_ids(SKIN_CHANGER_ROLE_IDS, mention_role=True)}\n"
            f"mobile skin role id {_fmt_bracket_ids(MOBILE_SKIN_CHANGER_ROLE_IDS, mention_role=True)}\n"
            f"owner role {_fmt_bracket_ids(OWNER_ROLE_IDS, mention_role=True)}"
        ),
        ephemeral=True,
    )


# ---------------- RUN BOTH TOGETHER ----------------
async def main():
    if not PUBLIC_BASE_URL:
        print("[ayesha] WARNING: PUBLIC_BASE_URL is not set - loader snippets and the kick watcher can't reach /heartbeat.")
    if not _log_channel_id() and not LOG_WEBHOOK_URL:
        print("[ayesha] WARNING: no log channel set - set LOG_CHANNEL_ID or LOG_WEBHOOK_URL.")
    config = uvicorn.Config(app, host="0.0.0.0", port=PORT, log_level="info")
    server = uvicorn.Server(config)
    await asyncio.gather(
        server.serve(),
        bot.start(DISCORD_TOKEN),
    )


if __name__ == "__main__":
    asyncio.run(main())
