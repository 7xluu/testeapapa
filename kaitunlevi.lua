if _G.AutoLeviathanFull_Loaded then
    local env = (getgenv and getgenv()) or _G
    if not env.ForceReload then
        print("[Auto Leviathan] Ya hay una instancia cargada. Para recargar: ejecuta  getgenv().ForceReload = true  y vuelve a ejecutar el script.")
        return
    end
    env.ForceReload = false
    print("[Auto Leviathan] Recarga forzada: la instancia anterior (menu y bucles) puede seguir activa.")
end
_G.AutoLeviathanFull_Loaded = true
repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Remote = RS:FindFirstChild("Remotes")
local CommF = Remote and Remote:FindFirstChild("CommF_")
local T, ModeDisplay
T, ModeDisplay = (function()
    local LANGUAGE_LABELS = { "English", "Español", "中文", "ไทย" }
    local LANG_CODE = { ["English"] = "en", ["Español"] = "es", ["中文"] = "zh", ["ไทย"] = "th" }
    local function NormalizeLanguage(value)
        if value == nil then
            return nil
        end
        local v = tostring(value):match("^%s*(.-)%s*$")
        if v == "" then
            return nil
        end
        if LANG_CODE[v] then
            return v
        end
        local low = v:lower():gsub("ñ", "n"):gsub("Ñ", "n"):gsub("[-_].*$", "")
        if low == "thai" or low == "th" or low == "thailand" or v == "ไทย" then
            return "ไทย"
        end
        if low == "chinese" or low == "zh" or low == "cn" or low == "china" then
            return "中文"
        end
        if low == "spanish" or low == "es" or low == "espanol" then
            return "Español"
        end
        if low == "english" or low == "en" then
            return "English"
        end
        return nil
    end
    local function LanguageCode()
        return LANG_CODE[_G.Language] or "en"
    end
    local LangTable = {
        ["ann.copied"] = { en = "DC link copied", es = "Enlace de Discord copiado", zh = "已复制 DC 链接", th = "คัดลอกลิงก์ DC แล้ว" },
        ["ann.copy"] = { en = "Copy DC Link", es = "Copiar enlace de Discord", zh = "复制 DC 链接", th = "คัดลอกลิงก์ DC" },
        ["ann.dc"] = { en = "DC Server", es = "Servidor de Discord", zh = "DC 服务器", th = "เซิร์ฟเวอร์ DC" },
        ["auto.buso"] = { en = "Auto Buso (Haki)", es = "Buso automático (Haki)", zh = "自动霸气 (Buso)", th = "บูโสะอัตโนมัติ (ฮาคิ)" },
        ["auto.fast"] = { en = "Auto Fast Mode", es = "Modo rápido automático", zh = "自动快速模式", th = "โหมดเร็วอัตโนมัติ" },
        ["auto.full"] = { en = "Full Auto Leviathan", es = "Leviathan automático completo", zh = "全自动利维坦", th = "ลีวายาธานอัตโนมัติเต็มรูปแบบ" },
        ["auto.ken"] = { en = "Auto Ken (Observation)", es = "Ken automático (Observación)", zh = "自动见闻色 (Ken)", th = "เคนอัตโนมัติ (ฮาคิสังเกต)" },
        ["auto.v3"] = { en = "Auto V3", es = "V3 automático", zh = "自动 V3", th = "V3 อัตโนมัติ" },
        ["auto.v4"] = { en = "Auto V4", es = "V4 automático", zh = "自动 V4", th = "V4 อัตโนมัติ" },
        ["boat.height"] = { en = "Boat Height", es = "Altura del barco", zh = "船高度", th = "ความสูงเรือ" },
        ["boat.speed"] = { en = "Boat Speed", es = "Velocidad del barco", zh = "船速度", th = "ความเร็วเรือ" },
        ["return.mode"] = { en = "Return Method", es = "Método de regreso", zh = "返航方式", th = "วิธีกลับ" },
        ["return.home"] = { en = "Home Button / Spawn Point", es = "Botón de inicio / Punto de aparición", zh = "Home Button / 重生点", th = "ปุ่ม Home / จุดเกิด" },
        ["return.boat"] = { en = "Return by Boat", es = "Regresar en barco", zh = "坐船返航", th = "กลับด้วยเรือ" },
        ["destination"] = { en = "Leviathan Destination", es = "Destino del Leviathan", zh = "自动利维坦目的地", th = "ปลายทางลีวายาธาน" },
        ["destination.tiki"] = { en = "Tiki", es = "Tiki", zh = "Tiki", th = "Tiki" },
        ["destination.hydra"] = { en = "Hydra", es = "Hydra", zh = "Hydra", th = "Hydra" },
        ["ignite.lantern"] = { en = "Ignite Lantern", es = "Encender la linterna", zh = "点燃灯笼", th = "จุดโคมไฟ" },
        ["bribe.cd"] = { en = "On Cooldown", es = "En enfriamiento", zh = "CD中", th = "กำลังคูลดาวน์" },
        ["bribe.done"] = { en = "Complete", es = "Completado", zh = "已完成", th = "เสร็จสิ้น" },
        ["bribe.unknown"] = { en = "Unknown", es = "Desconocido", zh = "未知", th = "ไม่ทราบ" },
        ["cruise.return"] = { en = "Return after 10 km", es = "Volver tras 10 km", zh = "航行10km后返回", th = "กลับหลังจาก 10 กม." },
        ["craft.auto"] = { en = "Auto Craft", es = "Fabricar automáticamente", zh = "自动制作", th = "คราฟต์อัตโนมัติ" },
        ["craft.auto.desc"] = { en = "Auto craft scrolls of selected quality", es = "Fabrica pergaminos de la calidad elegida", zh = "开启后按所选品质自动制作卷轴", th = "คราฟต์ม้วนตามระดับที่เลือกอัตโนมัติ" },
        ["craft.miss.item"] = { en = "Missing {k} ({a}/{b})", es = "Falta {k} ({a}/{b})", zh = "缺 {k} ({a}/{b})", th = "ขาด {k} ({a}/{b})" },
        ["craft.miss.progress"] = { en = "Missing progress {k} ({a}/{b})", es = "Falta progreso {k} ({a}/{b})", zh = "进度缺 {k} ({a}/{b})", th = "ความคืบหน้าขาด {k} ({a}/{b})" },
        ["craft.quality"] = { en = "Scroll Quality", es = "Calidad del pergamino", zh = "选择卷轴品质", th = "ระดับของม้วน" },
        ["craft.quality.desc"] = { en = "Auto craft scrolls when materials ready", es = "Fabrica cuando tengas materiales y progreso", zh = "材料/进度够时自动制作卷轴", th = "คราฟต์ม้วนอัตโนมัติเมื่อวัตถุดิบพร้อม" },
        ["webhook.send.fruit"] = { en = "Fruit Obtained (Legendary / Mythical)", es = "Fruta obtenida (Legendaria / Mítica)", zh = "果实获取（传说／神话）", th = "ได้รับผลไม้ (Legendary / Mythical)" },
        ["craft.roll"] = { en = "Auto Roll Fruit", es = "Girar fruta automáticamente", zh = "自动抽果实", th = "สุ่มผลไม้อัตโนมัติ" },
        ["craft.status"] = { en = "Status", es = "Estado", zh = "状态", th = "สถานะ" },
        ["craft.status.done"] = { en = "{name}: Crafted", es = "{name}: fabricado", zh = "{name}: 已制作", th = "{name}: คราฟต์แล้ว" },
        ["craft.status.error"] = { en = "Failed to get craft data", es = "No se pudieron obtener los datos de fabricación", zh = "获取制作数据失败", th = "ดึงข้อมูลการคราฟต์ไม่สำเร็จ" },
        ["craft.status.miss"] = { en = "{name}: {miss}", es = "{name}: {miss}", zh = "{name}: {miss}", th = "{name}: {miss}" },
        ["craft.status.noRecipe"] = { en = "Recipe not found: {name}", es = "Receta no encontrada: {name}", zh = "配方不存在: {name}", th = "ไม่พบสูตร: {name}" },
        ["craft.status.none"] = { en = "Off", es = "Desactivado", zh = "未开启", th = "ปิด" },
        ["craft.store"] = { en = "Auto Store Fruits", es = "Guardar frutas automáticamente", zh = "自动存果实", th = "เก็บผลไม้อัตโนมัติ" },
        ["craft.unlock"] = { en = "Auto Unlock & Craft Mythical Scroll", es = "Desbloquear y fabricar pergamino mítico", zh = "自动解锁并合成神话卷轴", th = "ปลดล็อกและคราฟต์ม้วนเทพนิยายอัตโนมัติ" },
        ["craft.unlock.desc"] = { en = "Builds only missing recipe amounts to unlock Mythical. Also enable Auto Craft for Mythical to keep crafting after the first one", es = "Fabrica solo las cantidades que faltan para desbloquear el mítico. Activa también la fabricación automática de míticos para continuar", zh = "只补齐解锁神话卷轴所需的数量；若还开启神话自动合成，完成首张后会继续循环", th = "คราฟต์เฉพาะจำนวนที่ขาดเพื่อปลดล็อกม้วนเทพนิยาย และเปิดคราฟต์ม้วนเทพนิยายเพื่อให้ทำต่อหลังม้วนแรก" },
        ["craft.unlock.done"] = { en = "Mythical Scroll crafted: auto unlock stopped", es = "Pergamino mítico fabricado: desbloqueo detenido", zh = "神话卷轴已合成：自动解锁已停止", th = "คราฟต์ม้วนเทพนิยายแล้ว: หยุดการปลดล็อกอัตโนมัติ" },
        ["craft.unlock.retry"] = { en = "Retrying craft", es = "Reintentando fabricación", zh = "重试制作", th = "ลองคราฟต์ใหม่" },
        ["craft.unlock.unknown"] = { en = "Mythical craft not confirmed: auto unlock stopped", es = "Fabricación mítica sin confirmar: desbloqueo detenido", zh = "神话制作未确认：自动解锁已停止", th = "ยืนยันการคราฟต์ม้วนเทพนิยายไม่ได้: หยุดการปลดล็อกอัตโนมัติ" },
        ["craft.unlock.wait"] = { en = "Waiting for the craft result", es = "Esperando el resultado de la fabricación", zh = "等待制作结果", th = "รอผลการคราฟต์" },
        ["dc.popup.close"] = { en = "Close", es = "Cerrar", zh = "关闭", th = "ปิด" },
        ["dc.popup.copied"] = { en = "Copied!", es = "¡Copiado!", zh = "已复制!", th = "คัดลอกแล้ว!" },
        ["dc.popup.copy"] = { en = "Copy Invite Link", es = "Copiar invitación", zh = "复制邀请链接", th = "คัดลอกลิงก์เชิญ" },
        ["dc.popup.desc"] = { en = "Join our Discord server for updates, keys and support.", es = "Únete a nuestro Discord para ver novedades, conseguir claves y recibir ayuda.", zh = "加入我们的 Discord 服务器，获取最新更新、钥匙和技术支持。", th = "เข้าร่วมเซิร์ฟเวอร์ Discord ของเราเพื่อรับอัปเดต คีย์ และความช่วยเหลือ" },
        ["dc.popup.hint"] = { en = "You can also select the link and copy it manually.", es = "También puedes seleccionar el enlace y copiarlo a mano.", zh = "也可以直接选中链接手动复制。", th = "หรือเลือกข้อความลิงก์แล้วคัดลอกเองก็ได้" },
        ["dc.popup.title"] = { en = "Join our Discord", es = "Únete a nuestro Discord", zh = "加入我们的 DC 服务器", th = "เข้าร่วม Discord ของเรา" },
        ["detail.bribe"] = { en = "Spy Bribe", es = "Soborno al espía", zh = "间谍贿赂", th = "สินบนสายลับ" },
        ["detail.follow"] = { en = "Following", es = "Siguiendo a", zh = "跟随", th = "กำลังตาม" },
        ["detail.no.boat"] = { en = "No boat", es = "Sin barco", zh = "船不存在", th = "ไม่มีเรือ" },
        ["detail.no.captain"] = { en = "No captain selected", es = "Sin capitán seleccionado", zh = "未选择队长", th = "ยังไม่ได้เลือกหัวหน้าทีม" },
        ["detail.not.seated"] = { en = "Not seated", es = "No sentado", zh = "未入座", th = "ยังไม่ได้นั่ง" },
        ["detail.seat"] = { en = "Current Seat", es = "Asiento actual", zh = "当前座位", th = "ที่นั่งปัจจุบัน" },
        ["detail.teammates"] = { en = "Teammates On Board", es = "Compañeros a bordo", zh = "船上队友", th = "เพื่อนร่วมทีมบนเรือ" },
        ["dragon.farm"] = { en = "Dragonstorm for Farming", es = "Usar Dragonstorm al farmear", zh = "刷海使用龙炮", th = "ใช้ Dragonstorm ตอนฟาร์ม" },
        ["dragon.leviathan"] = { en = "Dragonstorm vs Leviathan", es = "Dragonstorm contra el Leviathan", zh = "龙炮打利维坦", th = "Dragonstorm กับลีวายาธาน" },
        ["fast.attack"] = { en = "Fast Attack", es = "Ataque rápido", zh = "快速攻击", th = "โจมตีเร็ว" },
        ["follow.player"] = { en = "Follow Player", es = "Seguir jugador", zh = "跟随玩家", th = "ตามผู้เล่น" },
        ["fps.boost"] = { en = "FPS Boost", es = "Optimización de FPS", zh = "FPS 优化", th = "เพิ่ม FPS" },
        ["hunt.events"] = { en = "Keep Farming Sea Events When CD Is Ready", es = "Seguir farmeando eventos marinos cuando el CD esté listo", zh = "cd好了继续刷海上事件", th = "CD พร้อมแล้วฟาร์มอีเวนต์ทะเลต่อ" },
        ["hunt.events.desc"] = { en = "Fight sea events during hunt", es = "Ataca eventos marinos mientras busca al Leviathan", zh = "寻找利维坦途中打海上事件", th = "ต่อสู้กับอีเวนต์ทะเลระหว่างล่าลีวายาธาน" },
        ["hunt.select.events"] = { en = "Select Sea Events To Fight", es = "Eventos que debe atacar", zh = "选择攻击的海上事件", th = "เลือกอีเวนต์ทะเลที่จะต่อสู้" },
        ["hunt.select.events.desc"] = { en = "Only fight selected events, skip others (empty = all)", es = "Solo ataca los eventos marcados; el resto los ignora (vacío = todos)", zh = "只攻击选择的事件，未选择的不攻击继续开船（不选=全部）", th = "ต่อสู้เฉพาะอีเวนต์ที่เลือก ส่วนที่เหลือข้าม (ไม่เลือก = ทั้งหมด)" },
        ["hunt.skip.unselected"] = { en = "Skipped an unselected sea event", es = "Se omitió un evento marino no seleccionado", zh = "已跳过未选择的海上目标", th = "ข้ามอีเวนต์ทะเลที่ไม่ได้เลือกแล้ว" },
        ["info.ui"] = { en = "Info Display UI", es = "Panel de información", zh = "信息显示 UI", th = "แสดงข้อมูลบนหน้าจอ" },
        ["info.ui.desc"] = { en = "Show live info overlay at top", es = "Muestra un panel con información en vivo en pantalla", zh = "开启后屏幕顶部生成实时信息浮层", th = "แสดงแผงข้อมูลแบบเรียลไทม์ด้านบนหน้าจอ" },
        ["ken.status"] = { en = "Observation (Ken)", es = "Observación (Ken)", zh = "见闻色 (Ken)", th = "ฮาคิสังเกต (เคน)" },
        ["ken.status.fail"] = { en = "Could not enable (blocked or on cooldown)", es = "No se pudo activar (bloqueado o en enfriamiento)", zh = "无法开启（被限制或冷却中）", th = "เปิดไม่สำเร็จ (ถูกจำกัดหรือกำลังคูลดาวน์)" },
        ["ken.status.locked"] = { en = "Ken is not unlocked on this account", es = "Esta cuenta no tiene el Ken desbloqueado", zh = "该账号未解锁见闻色", th = "บัญชีนี้ยังไม่ได้ปลดล็อกเคน" },
        ["ken.status.off"] = { en = "Off", es = "Desactivado", zh = "未开启", th = "ปิด" },
        ["ken.status.on"] = { en = "Active", es = "Activo", zh = "已开启", th = "เปิดอยู่" },
        ["ken.status.trying"] = { en = "Enabling...", es = "Activando...", zh = "正在开启...", th = "กำลังเปิด..." },
        ["language"] = { en = "Language", es = "Idioma", zh = "语言", th = "ภาษา" },
        ["language.desc"] = { en = "Interface language. You can also switch it live from the executor with getgenv().language = \"ไทย\"", es = "Idioma de la interfaz. También puedes cambiarlo en vivo desde el ejecutor con getgenv().language = \"ไทย\"", zh = "界面语言。也可以在执行器里用 getgenv().language = \"ไทย\" 实时切换", th = "ภาษาของอินเทอร์เฟซ เปลี่ยนสดจาก executor ได้ด้วย getgenv().language = \"ไทย\"" },
        ["menu.keybind"] = { en = "Menu Keybind", es = "Tecla del menú", zh = "菜单快捷键", th = "ปุ่มลัดเปิดเมนู" },
        ["mode.captain"] = { en = "Captain", es = "Capitán", zh = "开船", th = "กัปตัน" },
        ["mode.follower"] = { en = "Follower", es = "Seguidor", zh = "跟随", th = "ผู้ตาม" },
        ["mode.select"] = { en = "Mode Select", es = "Selección de modo", zh = "模式选择", th = "เลือกโหมด" },
        ["notify.lang.changed"] = { en = "Language changed", es = "Idioma cambiado", zh = "语言已切换", th = "เปลี่ยนภาษาแล้ว" },
        ["notify.locked.hunt"] = { en = "In Follower mode the captain handles the hunt settings.", es = "En modo seguidor los ajustes de caza los lleva el Capitán.", zh = "跟随模式下，狩猎设置由开船的队长负责。", th = "ในโหมดผู้ตาม กัปตันจะเป็นคนจัดการตั้งค่าการล่า" },
        ["notify.locked.player"] = { en = "In Captain mode you do not pick who to follow. Switch to Follower.", es = "En modo Capitán no se elige a quién seguir. Cambia a Seguidor.", zh = "开船模式下不能选择跟随对象，请切换到跟随模式。", th = "ในโหมดกัปตันคุณไม่ต้องเลือกคนที่จะตาม ให้สลับไปโหมดผู้ตาม" },
        ["notify.locked.solo"] = { en = "Solo sea farming controls this switch. Turn solo farming off first.", es = "El modo en solitario controla este interruptor. Apaga antes el farmeo en solitario.", zh = "单人刷海模式控制此开关，请先关闭单人刷海。", th = "การฟาร์มอีเวนต์ทะเลแบบเดี่ยวควบคุมสวิตช์นี้ ปิดการฟาร์มแบบเดี่ยวก่อน" },
        ["notify.locked.title"] = { en = "Option locked", es = "Opción bloqueada", zh = "选项已锁定", th = "ตัวเลือกถูกล็อก" },
        ["notify.mode.captain"] = { en = "Captain mode: the player list is locked.", es = "Modo Capitán: la lista de jugadores queda bloqueada.", zh = "开船模式：玩家列表已锁定。", th = "โหมดกัปตัน: รายชื่อผู้เล่นถูกล็อก" },
        ["notify.mode.follower"] = { en = "Follower mode: pick who to follow. The captain handles the hunt settings.", es = "Modo seguidor: elige a quién seguir. Los ajustes de caza los lleva el Capitán.", zh = "跟随模式：选择要跟随的玩家，狩猎设置由开船的队长负责。", th = "โหมดผู้ตาม: เลือกคนที่จะตาม ส่วนการตั้งค่าการล่าให้กัปตันจัดการ" },
        ["notify.players.refreshed"] = { en = "Player list updated.", es = "Lista de jugadores actualizada.", zh = "玩家列表已更新。", th = "อัปเดตรายชื่อผู้เล่นแล้ว" },
        ["notify.ready"] = { en = "Auto Leviathan ready", es = "Leviathan automático listo", zh = "全自动利维坦已就绪", th = "Auto Leviathan พร้อมใช้งาน" },
        ["notify.title"] = { en = "RJR Hub Notify", es = "RJR Hub | Aviso", zh = "RJR Hub 通知", th = "แจ้งเตือน RJR Hub" },
        ["notstarted"] = { en = "Off", es = "Desactivado", zh = "未开启", th = "ปิด" },
        ["player.tween.speed"] = { en = "Player Move Speed", es = "Velocidad de desplazamiento", zh = "人物移动速度", th = "ความเร็วเคลื่อนที่ของผู้เล่น" },
        ["refresh.btn"] = { en = "Refresh Player List", es = "Actualizar lista de jugadores", zh = "刷新玩家列表", th = "รีเฟรชรายชื่อผู้เล่น" },
        ["remove.fog"] = { en = "Remove Fog", es = "Quitar la niebla", zh = "移除雾气", th = "ลบหมอก" },
        ["reset.data"] = { en = "Reset Stats", es = "Reiniciar estadísticas", zh = "重置属性点", th = "รีเซ็ตค่าสถานะ" },
        ["respawn.rebuy"] = { en = "Auto Respawn", es = "Reaparecer automático", zh = "自动重生", th = "เกิดใหม่อัตโนมัติ" },
        ["respawn.rebuy.desc"] = { en = "Auto respawn back to Tiki", es = "Reaparece automáticamente en Tiki", zh = "自动重生回Tiki", th = "เกิดใหม่อัตโนมัติกลับไปที่ Tiki" },
        ["sec.combat"] = { en = "Combat Settings", es = "Ajustes de combate", zh = "战斗设置", th = "ตั้งค่าการต่อสู้" },
        ["sec.haki"] = { en = "Haki & Race", es = "Haki y raza", zh = "霸气与种族", th = "ฮาคิและเผ่า" },
        ["sec.hunt"] = { en = "Hunt Settings", es = "Ajustes de caza", zh = "狩猎设置", th = "ตั้งค่าการล่า" },
        ["sec.main"] = { en = "Main", es = "Principal", zh = "主功能", th = "หลัก" },
        ["sec.mode"] = { en = "Mode", es = "Modo", zh = "模式", th = "โหมด" },
        ["sec.performance"] = { en = "Performance & Effects", es = "Rendimiento y efectos", zh = "性能与特效", th = "ประสิทธิภาพและเอฟเฟกต์" },
        ["sec.team"] = { en = "Teammates", es = "Compañeros", zh = "队友", th = "เพื่อนร่วมทีม" },
        ["sec.travel"] = { en = "Travel Settings", es = "Ajustes de navegación", zh = "航行设置", th = "ตั้งค่าการเดินทาง" },
        ["sel.weapon"] = { en = "Select Weapon", es = "Seleccionar arma", zh = "选择武器", th = "เลือกอาวุธ" },
        ["silent.aim"] = { en = "Silent aim (skills and shots)", es = "Apuntado silencioso (habilidades y disparos)", zh = "静默瞄准（技能与射击）", th = "เล็งแบบเงียบ (สกิลและการยิง)" },
        ["fruit.m1"] = { en = "Fruit M1", es = "M1 de fruta", zh = "果实 M1", th = "M1 ผลไม้" },
        ["skill.fruit"] = { en = "Skill Keys (Fruit)", es = "Teclas de habilidad (fruta)", zh = "技能按键（果实）", th = "ปุ่มสกิล (ผลไม้)" },
        ["skill.gun"] = { en = "Skill Keys (Gun)", es = "Teclas de habilidad (pistola)", zh = "技能按键（枪）", th = "ปุ่มสกิล (ปืน)" },
        ["skill.melee"] = { en = "Skill Keys (Melee)", es = "Teclas de habilidad (estilo de combate)", zh = "技能按键（近战）", th = "ปุ่มสกิล (หมัด)" },
        ["skill.sword"] = { en = "Skill Keys (Sword)", es = "Teclas de habilidad (espada)", zh = "技能按键（剑）", th = "ปุ่มสกิล (ดาบ)" },
        ["solo.seafarm"] = { en = "Solo Sea Event Farming", es = "Farmeo marino en solitario", zh = "单人刷海上事件", th = "ฟาร์มอีเวนต์ทะเลแบบเดี่ยว" },
        ["solo.boat"] = { en = "Solo Sea Farm Boat", es = "Barco para farmeo marino", zh = "刷海用船", th = "เรือสำหรับฟาร์มอีเวนต์ทะเล" },
        ["solo.no.targets"] = { en = "No sea-event targets selected; solo farming is idle", es = "No hay objetivos marinos seleccionados; el farmeo está inactivo", zh = "未勾选任何海上事件目标；单人刷海处于空闲，请先选择目标", th = "ยังไม่ได้เลือกเป้าหมายอีเวนต์ทะเล การฟาร์มเดี่ยวหยุดรอ โปรดเลือกเป้าหมาย" },
        ["solo.skip.unselected"] = { en = "Solo sea farm: skipped an unselected sea event", es = "Farmeo en solitario: se omitió un evento no seleccionado", zh = "单人刷海：已跳过未选择的海上目标", th = "ฟาร์มเดี่ยว: ข้ามอีเวนต์ทะเลที่ไม่ได้เลือกแล้ว" },
        ["status.current"] = { en = "Current Status", es = "Estado actual", zh = "当前状态", th = "สถานะปัจจุบัน" },
        ["status.detail"] = { en = "Details", es = "Detalles", zh = "详情", th = "รายละเอียด" },
        ["status.off"] = { en = "Disabled", es = "Desactivado", zh = "已关闭", th = "ปิดอยู่" },
        ["status.on"] = { en = "Enabled", es = "Activado", zh = "已开启", th = "เปิดอยู่" },
        ["status.prefix.follow"] = { en = "Following:", es = "Siguiendo:", zh = "跟随:", th = "กำลังตาม:" },
        ["status.stopped"] = { en = "Stopped", es = "Detenido", zh = "已停止", th = "หยุดแล้ว" },
        ["status.target"] = { en = "Target Status", es = "Estado del objetivo", zh = "目标状态", th = "สถานะเป้าหมาย" },
        ["stop.btn"] = { en = "Stop", es = "Detener", zh = "停止", th = "หยุด" },
        ["tab.announcement"] = { en = "Announcement", es = "Anuncio", zh = "公告", th = "ประกาศ" },
        ["tab.combat"] = { en = "Combat", es = "Combate", zh = "战斗", th = "การต่อสู้" },
        ["tab.config"] = { en = "Config", es = "Configuración", zh = "配置", th = "ตั้งค่า" },
        ["tab.craft"] = { en = "Misc", es = "Extras", zh = "其他", th = "อื่น ๆ" },
        ["tab.main"] = { en = "Leviathan", es = "Leviathan", zh = "利维坦", th = "ลีวายาธาน" },
        ["tab.perf"] = { en = "Performance", es = "Rendimiento", zh = "性能", th = "ประสิทธิภาพ" },
        ["tab.status"] = { en = "Leviathan", es = "Leviathan", zh = "利维坦", th = "ลีวายาธาน" },
        ["tab.webhook"] = { en = "Webhook", es = "Webhook", zh = "Webhook", th = "เว็บฮุก" },
        ["target.gate"] = { en = "Gate Spawned (Waiting to Open)", es = "Puerta aparecida (por abrir)", zh = "门已出现 待开启", th = "ประตูเกิดแล้ว (รอเปิด)" },
        ["target.heart"] = { en = "Heart", es = "Corazón", zh = "心脏", th = "หัวใจ" },
        ["target.hooked"] = { en = "Hooked", es = "Enganchado", zh = "已勾中", th = "เกี่ยวได้แล้ว" },
        ["target.hp"] = { en = "HP", es = "Vida", zh = "血量", th = "พลังชีวิต" },
        ["target.not.spawned"] = { en = "Not Spawned", es = "No apareció", zh = "未出现", th = "ยังไม่เกิด" },
        ["target.spawned"] = { en = "Spawned", es = "Aparecido", zh = "已出现", th = "เกิดแล้ว" },
        ["tp.enchant"] = { en = "Teleport to Enchant NPC", es = "Teletransporte al NPC de encantamiento", zh = "传送到附魔NPC", th = "วาร์ปไปหา NPC เสริมพลัง" },
        ["tab.enchant"] = { en = "Enchant", es = "Encantamiento", zh = "附魔", th = "เสริมพลัง" },
        ["enchant.weapon.type"] = { en = "Weapon Type", es = "Tipo de arma", zh = "武器类型", th = "ประเภทอาวุธ" },
        ["enchant.weapon"] = { en = "Weapon", es = "Arma", zh = "附魔武器", th = "อาวุธ" },
        ["enchant.refresh"] = { en = "Refresh Weapon List", es = "Actualizar lista de armas", zh = "刷新武器列表", th = "รีเฟรชรายการอาวุธ" },
        ["enchant.wanted"] = { en = "Stop after any selected enchant", es = "Detenerse al obtener cualquier encantamiento seleccionado", zh = "命中以下任一附魔后停止", th = "หยุดเมื่อได้การเสริมพลังที่เลือกอย่างใดอย่างหนึ่ง" },
        ["enchant.onheart"] = { en = "After 10 Mythical Scrolls, enchant on the next heart", es = "Encantar al obtener el siguiente corazón tras tener 10 pergaminos míticos", zh = "满10神话卷轴后，下次获得心脏时自动附魔", th = "เสริมพลังเมื่อได้หัวใจครั้งถัดไปหลังมีม้วนเทพนิยาย 10 ม้วน" },
        ["enchant.onheart.desc"] = { en = "Waits for the next heart count increase, then pauses navigation and rolls until a selected enchant is hit", es = "Espera al siguiente aumento de corazones, pausa la navegación y repite hasta obtener un encantamiento elegido", zh = "等待心脏数量增加后暂停导航并持续附魔，直到命中所选目标", th = "รอจำนวนหัวใจเพิ่ม จากนั้นหยุดการนำทางและสุ่มจนได้การเสริมพลังที่เลือก" },
        ["enchant.go.spawn"] = { en = "Go to Tiki Spawn NPC and set spawn", es = "Ir al NPC de aparición de Tiki y establecer el punto", zh = "前往 Tiki 重生点 NPC 并设置重生点", th = "ไปหา NPC จุดเกิด Tiki และตั้งจุดเกิด" },
        ["enchant.spawn.done"] = { en = "Tiki spawn point confirmed", es = "Punto de aparición de Tiki confirmado", zh = "已确认设置 Tiki 重生点", th = "ยืนยันการตั้งจุดเกิด Tiki แล้ว" },
        ["enchant.spawn.failed"] = { en = "Could not confirm the Tiki spawn point", es = "No se pudo confirmar el punto de aparición de Tiki", zh = "未能确认 Tiki 重生点设置成功", th = "ยืนยันจุดเกิด Tiki ไม่สำเร็จ" },
        ["enchant.spawn.wait"] = { en = "Waiting for navigation control", es = "Esperando el control de navegación", zh = "等待导航控制权", th = "กำลังรอสิทธิ์ควบคุมการนำทาง" },
        ["enchant.spawn.busy"] = { en = "Navigation is busy", es = "La navegación está ocupada", zh = "导航正被占用", th = "การนำทางกำลังถูกใช้งาน" },
        ["enchant.spawn.search"] = { en = "Finding the Tiki SpawnPoint NPC", es = "Buscando al NPC SpawnPoint de Tiki", zh = "正在查找 Tiki 重生点 NPC", th = "กำลังค้นหา NPC จุดเกิด Tiki" },
        ["enchant.spawn.move"] = { en = "Tweening to the Tiki SpawnPoint NPC", es = "Yendo al NPC SpawnPoint de Tiki", zh = "正在前往 Tiki 重生点 NPC", th = "กำลังเดินทางไปยัง NPC จุดเกิด Tiki" },
        ["enchant.spawn.notfound"] = { en = "Tiki SpawnPoint NPC not found", es = "No se encontró el NPC SpawnPoint de Tiki", zh = "找不到 Tiki 重生点 NPC", th = "ไม่พบ NPC จุดเกิด Tiki" },
        ["enchant.spawn.cancelled"] = { en = "Tiki spawn NPC tween was cancelled or did not reach the target", es = "El desplazamiento al NPC de aparición de Tiki se canceló o no llegó al destino", zh = "前往 Tiki 重生点 NPC 的移动已取消或未到达目标", th = "การเคลื่อนไปยัง NPC จุดเกิด Tiki ถูกยกเลิกหรือไปไม่ถึงเป้าหมาย" },
        ["enchant.status"] = { en = "Auto Enchant Status", es = "Estado de encantamiento automático", zh = "自动附魔状态", th = "สถานะเสริมพลังอัตโนมัติ" },
        ["ui.bribe"] = { en = "Bribe", es = "Soborno", zh = "贿赂", th = "สินบน" },
        ["ui.floatingball"] = { en = "Floating Button", es = "Botón flotante", zh = "悬浮球", th = "ปุ่มลอย" },
        ["ui.floatingball.desc"] = { en = "Draggable button to open/close this menu (hotkey G always works)", es = "Botón arrastrable para abrir/cerrar el menú (la tecla G siempre funciona)", zh = "可拖动的悬浮球，点击开关菜单（热键 G 始终可用）", th = "ปุ่มลากได้สำหรับเปิด/ปิดเมนูนี้ (ปุ่มลัด G ใช้ได้เสมอ)" },
        ["ui.details"] = { en = "Details", es = "Detalles", zh = "详情", th = "รายละเอียด" },
        ["ui.teammates"] = { en = "Teammates", es = "Compañeros", zh = "队友", th = "เพื่อนร่วมทีม" },
        ["webhook.auto"] = { en = "Auto Send Progress", es = "Enviar progreso automáticamente", zh = "自动发送进度", th = "ส่งความคืบหน้าอัตโนมัติ" },
        ["webhook.auto.desc"] = { en = "Master switch for auto sending; progress is sent every Send Interval seconds", es = "Interruptor general del envío automático; el progreso se envía cada «Intervalo» segundos", zh = "自动发送总开关；按「发送间隔」的秒数定时发送进度", th = "สวิตช์หลักของการส่งอัตโนมัติ; ส่งความคืบหน้าตามช่วงเวลาส่งที่ตั้งไว้" },
        ["webhook.interval"] = { en = "Send Interval (s)", es = "Intervalo (segundos)", zh = "发送间隔(秒)", th = "ช่วงเวลาส่ง (วินาที)" },
        ["webhook.off"] = { en = "Off", es = "Desactivado", zh = "未开启", th = "ปิด" },
        ["webhook.send.bribe"] = { en = "Send When Bribe CD Is Ready", es = "Enviar cuando el soborno esté listo", zh = "贿赂CD好时发送", th = "ส่งเมื่อสินบนพร้อม" },
        ["webhook.send.bribe.desc"] = { en = "Send once when bribe CD is ready", es = "Envía un aviso cuando termina la espera del soborno", zh = "贿赂CD结束时发送一次", th = "ส่งครั้งเดียวเมื่อคูลดาวน์สินบนพร้อม" },
        ["webhook.send.heartgain"] = { en = "Send On Heart Obtained", es = "Enviar al obtener un corazón", zh = "获得心脏时发送", th = "ส่งเมื่อได้รับหัวใจ" },
        ["webhook.send.heartgot"] = { en = "Send On Heart Hooked", es = "Enviar cuando se engancha el corazón", zh = "勾到心脏时发送", th = "ส่งเมื่อเกี่ยวหัวใจได้" },
        ["webhook.send.heartspawn"] = { en = "Send On Heart Spawn", es = "Enviar cuando aparece el corazón", zh = "心脏出现时发送", th = "ส่งเมื่อหัวใจเกิด" },
        ["webhook.send.leviathan"] = { en = "Send On Leviathan Spawn", es = "Enviar cuando aparece el Leviathan", zh = "利维坦出现时发送", th = "ส่งเมื่อลีวายาธานเกิด" },
        ["webhook.send.now"] = { en = "Send Now", es = "Enviar progreso ahora", zh = "立即发送进度", th = "ส่งตอนนี้" },
        ["webhook.send.progress"] = { en = "Periodic Sail Progress", es = "Enviar progreso periódicamente", zh = "定时发送航海进度", th = "ส่งความคืบหน้าการเดินเรือเป็นระยะ" },
        ["webhook.send.progress.desc"] = { en = "Send status/heart/scale/scroll counts every interval", es = "Envía estado, corazones, escamas y pergaminos cada cierto tiempo", zh = "每设定秒数发送 状态/心脏/鳞片/卷轴 数量", th = "ส่งสถานะ/หัวใจ/สเกล/จำนวนม้วนตามช่วงเวลา" },
        ["webhook.send.scrollgain"] = { en = "Send On Scroll Obtained", es = "Enviar al obtener un pergamino", zh = "获得卷轴时发送", th = "ส่งเมื่อได้รับม้วน" },
        ["webhook.send.enchant"] = { en = "Send Every Enchant Result", es = "Enviar cada resultado de encantamiento", zh = "每次附魔结果都发送", th = "ส่งผลการเสริมพลังทุกรอบ" },
        ["wh.title.enchant"] = { en = "Auto Enchant Result", es = "Resultado de encantamiento automático", zh = "自动附魔结果", th = "ผลการเสริมพลังอัตโนมัติ" },
        ["wh.enchant.weapon"] = { en = "Weapon", es = "Arma", zh = "武器", th = "อาวุธ" },
        ["wh.enchant.scroll"] = { en = "Scroll", es = "Pergamino", zh = "卷轴", th = "ม้วน" },
        ["wh.enchant.result"] = { en = "Result", es = "Resultado", zh = "结果", th = "ผลลัพธ์" },
        ["wh.enchant.hit"] = { en = "Selected target hit", es = "Objetivo seleccionado obtenido", zh = "命中所选目标", th = "ได้เป้าหมายที่เลือก" },
        ["wh.enchant.yes"] = { en = "YES", es = "SÍ", zh = "是", th = "ใช่" },
        ["wh.enchant.no"] = { en = "NO", es = "NO", zh = "否", th = "ไม่" },
        ["webhook.sending"] = { en = "Sending...", es = "Enviando...", zh = "发送中...", th = "กำลังส่ง..." },
        ["webhook.sent"] = { en = "Sent: ", es = "Enviado: ", zh = "已发送: ", th = "ส่งแล้ว: " },
        ["webhook.status"] = { en = "Send Status", es = "Enviar estado", zh = "发送状态", th = "ส่งสถานะ" },
        ["webhook.url"] = { en = "Webhook URL", es = "Enlace del webhook", zh = "Webhook 链接", th = "ลิงก์เว็บฮุก" },
        ["webhook.url.desc"] = { en = "Discord webhook URL (auto send progress)", es = "URL de Discord donde recibir el progreso", zh = "Discord Webhook 接收链接（自动发送进度）", th = "ลิงก์เว็บฮุก Discord (ส่งความคืบหน้าอัตโนมัติ)" },
        ["webhook.username"] = { en = "Sender Name", es = "Nombre del remitente", zh = "发送者名称", th = "ชื่อผู้ส่ง" },
        ["webhook.username.desc"] = { en = "Discord sender display name (default Auto Leviathan)", es = "Nombre que se muestra en Discord (por defecto Auto Leviathan)", zh = "Discord 消息发送者显示名（默认 Auto Leviathan）", th = "ชื่อที่แสดงใน Discord (ค่าเริ่มต้น Auto Leviathan)" },
        ["wh.bribe"] = { en = "Spy Bribe", es = "Soborno al espía", zh = "贿赂间谍", th = "สินบนสายลับ" },
        ["wh.crafted"] = { en = "Crafting", es = "Fabricación", zh = "制作", th = "การคราฟต์" },
        ["wh.field.display"] = { en = "Display Name", es = "Nombre visible", zh = "显示名称", th = "ชื่อที่แสดง" },
        ["wh.field.uid"] = { en = "User ID", es = "ID de usuario", zh = "用户ID", th = "User ID" },
        ["wh.field.user"] = { en = "Username", es = "Usuario", zh = "用户名", th = "ชื่อผู้ใช้" },
        ["wh.lowplayers"] = { en = "Low players", es = "Pocos jugadores", zh = "人数不足", th = "ผู้เล่นน้อย" },
        ["wh.lowplayers.desc"] = { en = "@everyone when server players (incl. you) < 5", es = "Avisa con @everyone cuando hay menos de 5 jugadores (contigo)", zh = "服务器人数(含自己)不足5人时 @everyone 通知", th = "แท็ก @everyone เมื่อจำนวนผู้เล่นในเซิร์ฟเวอร์ (รวมคุณ) น้อยกว่า 5" },
        ["wh.lowplayers.msg"] = { en = "Current players: ", es = "Jugadores actuales: ", zh = "当前人数: ", th = "จำนวนผู้เล่นตอนนี้: " },
        ["wh.material"] = { en = "Materials", es = "Materiales", zh = "材料", th = "วัตถุดิบ" },
        ["wh.msg.bribe.ready"] = { en = "[Auto Leviathan] Bribe CD ready - progress {n}/5", es = "[Auto Leviathan] Soborno disponible - progreso {n}/5", zh = "[Auto Leviathan] 贿赂CD已好 进度 {n}/5", th = "[Auto Leviathan] คูลดาวน์สินบนพร้อม - ความคืบหน้า {n}/5" },
        ["wh.msg.heartgain"] = { en = "[Auto Leviathan] Heart obtained!", es = "[Auto Leviathan] ¡Corazón obtenido!", zh = "[Auto Leviathan] 获得心脏!", th = "[Auto Leviathan] ได้รับหัวใจ!" },
        ["wh.msg.heartgot"] = { en = "[Auto Leviathan] Heart hooked!", es = "[Auto Leviathan] ¡Corazón enganchado!", zh = "[Auto Leviathan] 已勾到心脏!", th = "[Auto Leviathan] เกี่ยวหัวใจได้แล้ว!" },
        ["wh.msg.heartspawn"] = { en = "[Auto Leviathan] Heart spawned!", es = "[Auto Leviathan] ¡El corazón apareció!", zh = "[Auto Leviathan] 心脏出现!", th = "[Auto Leviathan] หัวใจเกิดแล้ว!" },
        ["wh.msg.leviathan"] = { en = "[Auto Leviathan] Leviathan spawned!", es = "[Auto Leviathan] ¡El Leviathan apareció!", zh = "[Auto Leviathan] 利维坦出现!", th = "[Auto Leviathan] ลีวายาธานเกิดแล้ว!" },
        ["wh.msg.scrollgain"] = { en = "[Auto Leviathan] Scroll obtained!", es = "[Auto Leviathan] ¡Pergamino obtenido!", zh = "[Auto Leviathan] 获得卷轴!", th = "[Auto Leviathan] ได้รับม้วน!" },
        ["wh.none"] = { en = "None", es = "Ninguno", zh = "无", th = "ไม่มี" },
        ["wh.scroll"] = { en = "Scrolls", es = "Pergaminos", zh = "卷轴", th = "ม้วน" },
        ["wh.sendfailed"] = { en = "Send Failed", es = "Error al enviar", zh = "发送失败", th = "ส่งไม่สำเร็จ" },
        ["wh.title.bribe"] = { en = "Bribe CD Ready", es = "Soborno disponible", zh = "贿赂CD已好", th = "คูลดาวน์สินบนพร้อม" },
        ["wh.title.heartgain"] = { en = "Heart Obtained", es = "Corazón obtenido", zh = "获得心脏", th = "ได้รับหัวใจ" },
        ["wh.title.heartgot"] = { en = "Heart Hooked", es = "Corazón enganchado", zh = "已勾到心脏", th = "เกี่ยวหัวใจได้" },
        ["wh.title.heartspawn"] = { en = "Heart Spawned", es = "Corazón aparecido", zh = "心脏出现", th = "หัวใจเกิด" },
        ["wh.title.leviathan"] = { en = "Leviathan Spawned", es = "Leviathan apareció", zh = "利维坦出现", th = "ลีวายาธานเกิด" },
        ["wh.title.lowplayers"] = { en = "Low Players", es = "Pocos jugadores", zh = "人数不足", th = "ผู้เล่นน้อย" },
        ["wh.title.manual"] = { en = "Manual Send", es = "Envío manual", zh = "手动发送", th = "ส่งด้วยตนเอง" },
        ["wh.title.progress"] = { en = "Sail Progress", es = "Progreso de navegación", zh = "航海进度", th = "ความคืบหน้าการเดินเรือ" },
        ["wh.title.scrollgain"] = { en = "Scroll Obtained", es = "Pergamino obtenido", zh = "获得卷轴", th = "ได้รับม้วน" },
    }
    local function T(key)
        local entry = LangTable[key]
        if not entry then
            return key
        end
        return entry[LanguageCode()] or entry.en or entry.es or entry.zh or entry.th or key
    end
    local function ModeDisplay()
        return (_G.Mode == "Capitán") and T("mode.captain") or T("mode.follower")
    end
    _G.RJR_LangFromLoader = (getgenv and NormalizeLanguage(getgenv().language)) ~= nil
    _G.Language = (getgenv and NormalizeLanguage(getgenv().language))
        or NormalizeLanguage(_G.Language)
        or "English"
    if getgenv then
        getgenv().language = _G.Language
    end
    _G.RJR_LanguageLabels = LANGUAGE_LABELS
    _G.RJR_NormalizeLanguage = NormalizeLanguage
    _G.RJR_LanguageCode = LanguageCode
    return T, ModeDisplay
end)()
_G.Mode = _G.Mode or "Capitán"
_G.FollowTarget = _G.FollowTarget or ""
_G.AutoLeviathanFull = false
_G.StopTween = false
if _G.ShowInfoUI == nil then _G.ShowInfoUI = false end
if _G.SilentAim == nil then _G.SilentAim = true end
if _G.SelectWeapon == nil then _G.SelectWeapon = "Sword" end
if _G.SkillMelee == nil then _G.SkillMelee = {"Z", "X", "C"} end
if _G.SkillSword == nil then _G.SkillSword = {"Z", "X"} end
if _G.FruitM1 == nil then _G.FruitM1 = false end
if _G.SkillFruit == nil then _G.SkillFruit = {"X"} end
if _G.SkillGun == nil then _G.SkillGun = {"Z", "X"} end
if _G.FastAttack_Mode == nil then _G.FastAttack_Mode = "2" end
if _G.AutoBuso == nil then _G.AutoBuso = true end
if _G.AutoKen == nil then _G.AutoKen = false end
if _G.FastAttack == nil then _G.FastAttack = false end
if _G.DragonGunFarm == nil then _G.DragonGunFarm = false end
if _G.DragonGunLeviathan == nil then _G.DragonGunLeviathan = false end
if _G.RemoveFog == nil then _G.RemoveFog = false end
if _G.AutoFastMode == nil then _G.AutoFastMode = false end
if _G.FPSBoost == nil then _G.FPSBoost = false end
if _G.AutoV3 == nil then _G.AutoV3 = false end
if _G.AutoV4 == nil then _G.AutoV4 = false end
if _G.BoatLockY == nil then _G.BoatLockY = 100 end
if _G.BoatHeight == nil then _G.BoatHeight = _G.BoatLockY end
if _G.BoatSpeed == nil then _G.BoatSpeed = 180 end
if _G.PlayerTweenSpeed == nil then _G.PlayerTweenSpeed = 185 end
if _G.FollowerSeatTrySeconds == nil then _G.FollowerSeatTrySeconds = 2 end
if _G.ReturnMode == nil then _G.ReturnMode = "Boat" end
if _G.LeviathanDestination == nil then _G.LeviathanDestination = "Tiki" end
if _G.IgniteLantern == nil then _G.IgniteLantern = false end
if _G.TeleportEnchantNPC == nil then _G.TeleportEnchantNPC = false end
if _G.AutoCraftScrolls == nil then _G.AutoCraftScrolls = false end
if _G.CraftQuality == nil then _G.CraftQuality = "None" end
if _G.AutoUnlockMythical == nil then _G.AutoUnlockMythical = false end
if _G.AutoEnchantOnHeart == nil then _G.AutoEnchantOnHeart = false end
if _G.EnchantWeaponType == nil then _G.EnchantWeaponType = "Sword" end
if _G.EnchantWeaponName == nil then _G.EnchantWeaponName = "" end
if _G.EnchantWanted == nil then _G.EnchantWanted = {} end
if _G.AutoRandomFruit == nil then _G.AutoRandomFruit = false end
if _G.WebhookSendFruit == nil then _G.WebhookSendFruit = true end
if _G.AutoStoreFruits == nil then _G.AutoStoreFruits = false end
if _G.HuntFightEvents == nil then _G.HuntFightEvents = false end
if _G.SoloSeaFarm == nil then _G.SoloSeaFarm = false end
if _G.SoloSeaBoat == nil then _G.SoloSeaBoat = "Beast Hunter" end
if _G.RespawnRebuy == nil then _G.RespawnRebuy = false end
if _G.CruiseReturn == nil then _G.CruiseReturn = true end
if _G.HuntSelectEvents == nil then _G.HuntSelectEvents = {} end
if _G.WebhookURL == nil then _G.WebhookURL = "" end
if _G.WebhookUsername == nil then _G.WebhookUsername = "Auto Leviathan" end
if _G.AutoWebhook == nil then _G.AutoWebhook = false end
if _G.WebhookInterval == nil then _G.WebhookInterval = 60 end
if _G.WebhookSendProgress == nil then _G.WebhookSendProgress = false end
if _G.WebhookSendBribeReady == nil then _G.WebhookSendBribeReady = false end
if _G.WebhookSendLeviathan == nil then _G.WebhookSendLeviathan = false end
if _G.WebhookSendHeartSpawn == nil then _G.WebhookSendHeartSpawn = false end
if _G.WebhookSendHeartGot == nil then _G.WebhookSendHeartGot = false end
if _G.WebhookSendHeartGain == nil then _G.WebhookSendHeartGain = false end
if _G.WebhookSendScrollGain == nil then _G.WebhookSendScrollGain = false end
if _G.WebhookSendEnchantResult == nil then _G.WebhookSendEnchantResult = true end
if _G.WebhookSendLowPlayers == nil then _G.WebhookSendLowPlayers = false end
local Character = LocalPlayer.Character
local HD = Character and Character:FindFirstChild("Humanoid")
local HRP = Character and Character:FindFirstChild("HumanoidRootPart")
local CurrentTween = nil
local NavigationOwner = nil
local EnchantHandoff = { requested = false, parked = {}, claimed = false }
function EnchantHandoff.Park(role)
    if not EnchantHandoff.requested then return false end
    EnchantHandoff.parked[role] = true
    while EnchantHandoff.requested and _G.AutoLeviathanFull do
        task.wait(0.1)
    end
    EnchantHandoff.parked[role] = nil
    return true
end
function EnchantHandoff.Release()
    EnchantHandoff.requested = false
    EnchantHandoff.claimed = false
    EnchantHandoff.returning = false
    EnchantHandoff.boat, EnchantHandoff.seat = nil, nil
    EnchantHandoff.character = nil
end
local LastAttackTime = 0
local SkillCoolDown = false
local CombatAPI = {}
local AttackSeedCache, AttackSeedAt = nil, 0
local AttackNet, AttackRegisterAttack, AttackRegisterHit, AttackSeedRemote = nil, nil, nil, nil
local AttackObfuscatedRemote, AttackObfuscatedId = nil, nil
local FightTarget = nil
local AttackModel = nil
local AttackStandFn = nil
local StatusText = T("notstarted")
local StatusPrefix = ""
local TranslateStatus, SetStatus
TranslateStatus, SetStatus = (function(LanguageCode)
    local StatusStatic = {
        ["Barco viejo inservible: espero el reinicio para recomprar"] = { en = "Old boat unusable: waiting for the reset to rebuy", zh = "旧船不可用 等待重生后重买", th = "เรือเก่าใช้ไม่ได้: รอรีเซ็ตเพื่อซื้อใหม่" },
        ["No pude bajarme antes de comprar: voy igual al vendedor"] = { en = "Failed to unseat before buying, still heading to dealer", zh = "买船前下船失败 仍尝试前往卖船点", th = "ลงจากที่นั่งไม่สำเร็จก่อนซื้อ แต่ยังมุ่งหน้าไปหาคนขาย" },
        ["No llegué al vendedor de barcos: reintentando"] = { en = "Did not reach boat dealer, retrying", zh = "未到达卖船点 稍后重试买船", th = "ไปไม่ถึงคนขายเรือ กำลังลองใหม่" },
        ["El barco desapareció: vuelo a comprar otro"] = { en = "Boat gone, flying to buy new boat", zh = "船已消失 平滑飞行去买船", th = "เรือหายไป กำลังบินไปซื้อเรือใหม่" },
        ["Barco nuevo comprado: esperando a los compañeros"] = { en = "New boat bought, waiting for teammates", zh = "新船已买 等待队友上船", th = "ซื้อเรือใหม่แล้ว กำลังรอเพื่อนร่วมทีม" },
        ["Barco hundido (Y<0): lo abandono y compro otro"] = { en = "Boat sank (Y<0), abandoning it and buying another", zh = "船沉了 (Y<0) 放弃这艘船 重新买船", th = "เรือจม (Y<0) ทิ้งเรือและซื้อลำใหม่" },
        ["Crucero atascado: bajo y vuelvo a subir para reiniciar"] = { en = "Cruise stuck, getting off and back on to restart", zh = "巡航卡住 下船再上船重新启动", th = "ล่องเรือค้าง ลงแล้วขึ้นใหม่เพื่อเริ่มใหม่" },
        ["El capitán volvió al barco: dejo de pelear y vuelvo"] = { en = "Captain back on boat, returning to boat", zh = "队长已回船 停止战斗 返回船上", th = "กัปตันกลับขึ้นเรือแล้ว กำลังกลับไปที่เรือ" },
        ["Farmeo marino: comprobando salir del asiento"] = { en = "Sea farm: making sure I'm out of the seat", zh = "刷海上事件 检查是否已离开座位", th = "ฟาร์มอีเวนต์ทะเล: ตรวจว่าลุกจากที่นั่งแล้ว" },
        ["Pelea a pie: comprobando salir del asiento"] = { en = "Fighting on foot: making sure I'm out of the seat", zh = "下船战斗 检查是否已离开座位", th = "ต่อสู้นอกเรือ: ตรวจว่าลุกจากที่นั่งแล้ว" },
        ["No consigo bajarme: salgo de este combate"] = { en = "Failed to unseat, exiting this combat", zh = "下船反复失败 退出本轮战斗", th = "ลงจากที่นั่งไม่สำเร็จ ออกจากการต่อสู้นี้" },
        ["Leviathan no encontrado por ahora: sigo esperando"] = { en = "Leviathan not found yet, still waiting", zh = "利维坦暂时未找到 继续等待出现", th = "ยังไม่พบลีวายาธาน กำลังรอต่อไป" },
        ["Vida recuperada: sigo atacando"] = { en = "HP restored, resuming attack", zh = "血量已恢复 继续攻击", th = "พลังชีวิตกลับมาแล้ว กลับไปโจมตี" },
        ["Sigo sentado antes de atacar: me bajo a la fuerza"] = { en = "Still seated, forcing unseat", zh = "攻击前发现仍坐着 强制下船", th = "ยังนั่งอยู่ บังคับให้ลุก" },
        ["Enganche fallido: no hay corazón"] = { en = "Hook failed, no heart", zh = "勾心脏失败 心脏不存在", th = "เกี่ยวไม่สำเร็จ ไม่มีหัวใจ" },
        ["Enganche fallido: el barco no tiene asiento de arpón"] = { en = "Hook failed, no harpoon seat on boat", zh = "勾心脏失败 船上没有鱼叉座位", th = "เกี่ยวไม่สำเร็จ เรือไม่มีที่นั่งฉมวก" },
        ["Enganche: no estoy en el timón, salto esta ronda"] = { en = "Hook: not on helm, skipping round", zh = "勾心脏 调整前不在驾驶座 跳过本轮", th = "เกี่ยว: ไม่ได้อยู่ที่พวงมาลัย ข้ามรอบนี้" },
        ["Enganche: me caí del asiento, dejo de girar"] = { en = "Hook: fell off seat, stopping aim", zh = "勾心脏 调整中掉座 停止调整", th = "เกี่ยว: ตกจากที่นั่ง หยุดการเล็ง" },
        ["Enganche fallido: no pude bajarme, salto la ronda"] = { en = "Hook failed, unseat failed, skipping round", zh = "勾心脏失败 下船失败 跳过本轮", th = "เกี่ยวไม่สำเร็จ ลงจากที่นั่งไม่สำเร็จ ข้ามรอบนี้" },
        ["Enganche fallido: no pude subir al asiento del arpón"] = { en = "Hook failed, could not board harpoon seat", zh = "勾心脏失败 上鱼叉座位失败", th = "เกี่ยวไม่สำเร็จ ขึ้นที่นั่งฉมวกไม่ได้" },
        ["Enganche: el corazón desapareció"] = { en = "Hook: heart gone", zh = "勾心脏 心脏已消失", th = "เกี่ยว: หัวใจหายไปแล้ว" },
        ["Enganche fallido: bajo del arpón para reintentar"] = { en = "Hook missed, unseating for next round", zh = "勾心脏 未勾中 下鱼叉座准备下一轮", th = "เกี่ยวพลาด ลงจากที่นั่งเพื่อรอบถัดไป" },
        ["Enganche: la proa no apunta al corazón, no disparo esta ronda"] = { en = "Bow is not aimed at the heart, skipping this shot", zh = "船头没有对准心脏 本轮不发射鱼叉", th = "หัวเรือยังไม่หันเข้าหาหัวใจ ข้ามการยิงรอบนี้" },
        ["Enganche: la proa se movió, vuelvo a alinearla"] = { en = "Bow moved, aligning it again before firing", zh = "船头跑偏了 回到驾驶座重新对准", th = "หัวเรือเบี้ยว กลับไปจัดแนวใหม่ก่อนยิง" },
        ["No pude bajar del arpón: intento la siguiente ronda"] = { en = "Hook: unseat failed, retrying next round", zh = "勾心脏 下鱼叉座失败 仍尝试下一轮", th = "เกี่ยว: ลงจากที่นั่งไม่สำเร็จ จะลองรอบถัดไป" },
        ["¡Corazón enganchado!"] = { en = "Heart hooked", zh = "勾心脏成功", th = "เกี่ยวหัวใจได้แล้ว" },
        ["Fallo: el corazón no quedó enganchado"] = { en = "Hook failed, heart not hooked", zh = "勾心脏失败 心脏未勾中", th = "เกี่ยวไม่สำเร็จ ยังไม่ได้หัวใจ" },
        ["En la puerta del Leviathan: esperando a que aparezca"] = { en = "At the Leviathan gate, waiting for it to appear", zh = "已到利维坦之门 等待利维坦出现", th = "อยู่ที่ประตูลีวายาธาน กำลังรอให้ปรากฏ" },
        ["Leviathan apareció: empiezo el combate"] = { en = "Leviathan spawned, starting combat", zh = "利维坦已出现 开始战斗", th = "ลีวายาธานเกิดแล้ว เริ่มต่อสู้" },
        ["Menos de 200 en 30 s: bajo y vuelvo a subir para reiniciar"] = { en = "Moved <200 in 30s, reseating and restarting", zh = "30秒内移动不足200 下船重上重开驱动", th = "เคลื่อนที่น้อยกว่า 200 ใน 30 วินาที กลับขึ้นที่นั่งและเริ่มใหม่" },
        ["Atascado y no pude bajarme: sigo esperando"] = { en = "Stuck and unseat failed, waiting", zh = "卡船且下船失败 继续等待", th = "ติดค้างและลงจากที่นั่งไม่สำเร็จ กำลังรอ" },
        ["Volviendo a Tiki"] = { en = "Returning to Tiki", zh = "回Tiki 返航中", th = "กำลังกลับไป Tiki" },
        ["Volviendo a Tiki: el corazón desapareció, cancelo"] = { en = "Returning to Tiki, heart gone, aborting", zh = "回Tiki 心脏已消失 中断航程", th = "กำลังกลับไป Tiki หัวใจหายไป ยกเลิก" },
        ["El corazón desapareció: dejo de volver a Tiki"] = { en = "Heart gone, stopping return to Tiki", zh = "心脏已消失 立即停止返回Tiki", th = "หัวใจหายไป หยุดการกลับ Tiki" },
        ["Debajo del corazón: espero 1.5 s"] = { en = "Under heart, waiting 1.5s", zh = "回Tiki 已到心脏正下方 等待1.5秒", th = "อยู่ใต้หัวใจ รอ 1.5 วินาที" },
        ["De vuelta en Tiki: espero a que el corazón desaparezca"] = { en = "Back at Tiki, waiting for the heart to disappear", zh = "已回到 Tiki 等待心脏消失", th = "กลับถึง Tiki แล้ว รอให้หัวใจหายไป" },
        ["Se agotó la espera de compañeros"] = { en = "Timed out waiting for teammates", zh = "等待队友超时 不再等待", th = "รอเพื่อนร่วมทีมนานเกินไป" },
        ["Esperando compañeros: el capitán sube al timón primero"] = { en = "Waiting for team, captain helms first", zh = "等待队友 队长先上驾驶座", th = "กำลังรอทีม ให้กัปตันขับก่อน" },
        ["El barco desapareció: vuelvo a comprarlo"] = { en = "Boat gone, rebuying", zh = "等待队友 船已消失 返回重新买船", th = "เรือหายไป กำลังซื้อใหม่" },
        ["El barco nuevo no tiene timón: vuelvo a comprar"] = { en = "New boat has no helm, rebuying", zh = "等待队友 新船无驾驶座 返回重买", th = "เรือใหม่ไม่มีพวงมาลัย กำลังซื้อใหม่" },
        ["El barco desapareció mientras esperaba: vuelvo a comprar"] = { en = "Boat gone while waiting, rebuying", zh = "等待队友期间船已消失 返回重新买船", th = "เรือหายไประหว่างรอ กำลังซื้อใหม่" },
        ["El compañero más cercano está a más de 10000: vuelvo a comprar barco"] = { en = "Nearest teammate >10000, rebuying boat", zh = "最近的队员超过10000 回去重新买船", th = "เพื่อนร่วมทีมที่ใกล้ที่สุดเกิน 10000 กำลังซื้อเรือใหม่" },
        ["Compañeros demasiado lejos: vuelvo al muelle a comprar"] = { en = "Teammate too far, returning to dock to rebuy", zh = "队友距离过远 回码头重新买船", th = "เพื่อนร่วมทีมห่างเกินไป กลับท่าเพื่อซื้อใหม่" },
        ["No pude bajarme: sigo intentando pelear"] = { en = "Unseat failed, retrying combat", zh = "下船失败 继续尝试战斗", th = "ลงจากที่นั่งไม่สำเร็จ ลองต่อสู้อีกครั้ง" },
        ["No pude subir al timón: vuelvo al bucle principal"] = { en = "Failed to helm, back to main loop", zh = "上驾驶座失败 返回主循环", th = "ขับเรือไม่สำเร็จ กลับไปลูปหลัก" },
        ["Farmeo en solitario: no espero compañeros"] = { en = "Solo farm: skipping teammate wait", zh = "单人刷海 跳过等待队友", th = "ฟาร์มแบบเดี่ยว: ข้ามการรอเพื่อนร่วมทีม" },
        ["Esperando a 4 compañeros a bordo"] = { en = "Waiting for 4 teammates", zh = "等待4名队友上船", th = "กำลังรอเพื่อนร่วมทีม 4 คน" },
        ["4 compañeros a bordo: navego en 0.5 s"] = { en = "4 teammates aboard, sailing in 0.5s", zh = "4名队友已上船 等待0.5秒后开始航海", th = "เพื่อนร่วมทีมครบ 4 คนบนเรือ จะแล่นใน 0.5 วินาที" },
        ["4 compañeros a bordo: listos para farmear"] = { en = "4 teammates aboard, ready to farm", zh = "4名队友已上船 准备开船刷海", th = "เพื่อนร่วมทีมครบ 4 คนบนเรือ พร้อมฟาร์ม" },
        ["Leviathan apareció: dejo el farmeo y voy a cazarlo"] = { en = "Leviathan spawned, switching to hunt", zh = "利维坦出现 停止刷海 转猎杀", th = "ลีวายาธานเกิดแล้ว เปลี่ยนไปล่า" },
        ["Farmeo marino: peleando a pie"] = { en = "Farming event, fighting", zh = "刷海上事件 下船战斗中", th = "กำลังฟาร์มอีเวนต์ ต่อสู้อยู่" },
        ["Corazón enganchado: subo al timón"] = { en = "Heart hooked, boarding helm", zh = "心脏已勾中 上驾驶座", th = "เกี่ยวหัวใจได้แล้ว กำลังขึ้นไปที่พวงมาลัย" },
        ["El corazón desapareció: voy al muelle a comprar barco"] = { en = "Heart gone, going to buy new boat", zh = "心脏已消失 前往码头买新船", th = "หัวใจหายไป กำลังไปซื้อเรือใหม่" },
        ["El barco desapareció: compro uno nuevo sin esperar el corazón"] = { en = "Boat gone, buying new boat now", zh = "船已消失 不等心脏 直接买新船", th = "เรือหายไป กำลังซื้อเรือใหม่ทันที" },
        ["El corazón desapareció y no pude bajarme: voy igual a comprar"] = { en = "Heart gone, unseat failed, heading to buy", zh = "心脏已消失 下船失败 仍尝试前往买船", th = "หัวใจหายไป ลงจากที่นั่งไม่สำเร็จ กำลังไปซื้อ" },
        ["El barco desapareció durante la caza: vuelvo al bucle principal"] = { en = "Boat gone during hunt, back to main loop", zh = "猎杀中船已消失 停止猎杀 回主循环", th = "เรือหายไประหว่างล่า กลับไปลูปหลัก" },
        ["Me caí del asiento: vuelvo al timón"] = { en = "Fell off seat, re-helming", zh = "猎杀中掉座 尝试重新上驾驶座", th = "ตกจากที่นั่ง กลับไปขับใหม่" },
        ["No pude volver al barco: vuelvo al bucle principal"] = { en = "Re-board failed, back to main loop", zh = "猎杀中重新上船失败 回主循环", th = "กลับขึ้นเรือไม่สำเร็จ กลับไปลูปหลัก" },
        ["La puerta del Leviathan apareció: detengo el barco"] = { en = "Leviathan gate spawned, stopping boat", zh = "利维坦之门已出现 停船", th = "ประตูลีวายาธานเกิดแล้ว หยุดเรือ" },
        ["El barco desapareció mientras esperaba: dejo la caza"] = { en = "Boat gone while waiting, stopping hunt", zh = "等待队友期间船已消失 停止猎杀", th = "เรือหายไประหว่างรอ หยุดการล่า" },
        ["Buscando al Leviathan: sigo navegando"] = { en = "Hunting Leviathan, continue sailing", zh = "寻找利维坦 继续航行", th = "กำลังล่าลีวายาธาน แล่นเรือต่อไป" },
        ["La caza terminó con error: reinicio"] = { en = "Hunt error, restarting", zh = "猎杀异常退出 重新开始", th = "การล่ามีข้อผิดพลาด กำลังเริ่มใหม่" },
        ["No pude bajarme: reintento"] = { en = "Unseat failed, retrying", zh = "下船失败 回主循环重试", th = "ลงจากที่นั่งไม่สำเร็จ กำลังลองใหม่" },
        ["Leviathan no derrotado: reinicio"] = { en = "Leviathan not defeated, restarting", zh = "利维坦未击败 重新开始", th = "ยังไม่กำจัดลีวายาธาน กำลังเริ่มใหม่" },
        ["Leviathan derrotado"] = { en = "Leviathan defeated", zh = "利维坦已击败", th = "กำจัดลีวายาธานแล้ว" },
        ["El corazón apareció: engancho en 5 s"] = { en = "Heart spawned, hooking in 5s", zh = "心脏已出现 等待5秒后勾心脏", th = "หัวใจเกิดแล้ว จะเกี่ยวใน 5 วินาที" },
        ["Corazón detectado: continúo con el enganche"] = { en = "Heart detected, continuing hook", zh = "检测到心脏 继续勾心脏流程", th = "ตรวจพบหัวใจ เกี่ยวต่อไป" },
        ["Esperando el estado del soborno (no disponible)"] = { en = "Could not get bribe status", zh = "等待贿赂状态 无法获取", th = "ดึงสถานะสินบนไม่สำเร็จ" },
        ["Leviathan detectado: voy a cazarlo"] = { en = "Leviathan detected, hunting", zh = "检测到利维坦 直接猎杀", th = "ตรวจพบลีวายาธาน กำลังล่า" },
        ["Soborno completado: empiezo la caza del Leviathan"] = { en = "Bribe done, hunting Leviathan", zh = "贿赂完毕 开始猎杀利维坦", th = "สินบนเสร็จแล้ว กำลังล่าลีวายาธาน" },
        ["Soborno incompleto: farmeo eventos mientras espero"] = { en = "Bribe incomplete, farming events", zh = "贿赂未完成 刷海上事件等CD", th = "สินบนยังไม่ครบ กำลังฟาร์มอีเวนต์" },
        ["Farmeo en solitario: empiezo a patrullar"] = { en = "Solo farm: starting patrol", zh = "单人刷海 开始巡海", th = "ฟาร์มเดี่ยว: เริ่มลาดตระเวน" },
        ["Siguiendo: el barco está lejos, me acerco volando"] = { en = "Following, boat far, flying closer", zh = "跟随 船离得远 平滑飞行靠近", th = "กำลังตาม เรืออยู่ไกล บินเข้าไปใกล้" },
        ["Siguiendo: no hay asientos libres (¿4/4?)"] = { en = "Following, no free seat (4/4?)", zh = "跟随 没有空座位 (4/4已满?)", th = "กำลังตาม ไม่มีที่นั่งว่าง (4/4?)" },
        ["El corazón desapareció: subo al barco a seguir"] = { en = "Heart gone, boarding to follow", zh = "心脏已消失 上船跟随", th = "หัวใจหายไป ขึ้นเรือเพื่อตามต่อ" },
        ["Corazón enganchado: subo al cañón"] = { en = "Heart hooked, boarding cannon", zh = "心脏已勾中 上船坐炮台", th = "เกี่ยวหัวใจได้แล้ว กำลังขึ้นไปที่ปืนใหญ่" },
        ["En espera en el barco (corazón enganchado)"] = { en = "On standby on boat (heart hooked)", zh = "在船上待命 (心脏已勾中)", th = "ยืนรออยู่บนเรือ (เกี่ยวหัวใจได้แล้ว)" },
        ["Corazón enganchado: sigo al capitán"] = { en = "Heart hooked, following captain", zh = "心脏已勾中 跟随队长", th = "เกี่ยวหัวใจได้แล้ว กำลังตามกัปตัน" },
        ["Leviathan apareció: cancelo el viaje a la puerta"] = { en = "Leviathan spawned, canceling gate teleport", zh = "利维坦出现 取消门传送", th = "ลีวายาธานเกิดแล้ว ยกเลิกการวาร์ปไปประตู" },
        ["Leviathan apareció y no pude bajarme: reintentando"] = { en = "Leviathan spawned, unseat failed, retrying", zh = "利维坦出现 下船失败 重试中", th = "ลีวายาธานเกิดแล้ว ลงจากที่นั่งไม่สำเร็จ กำลังลองใหม่" },
        ["Leviathan apareció: me bajo a pelear"] = { en = "Leviathan spawned, unseating to fight", zh = "利维坦出现 下船战斗", th = "ลีวายาธานเกิดแล้ว ลงจากที่นั่งเพื่อต่อสู้" },
        ["El capitán bajó y yo no puedo: reintentando"] = { en = "Captain off, unseat failed, retrying", zh = "队长已下船 下船失败 重试中", th = "กัปตันลงจากเรือ ลงจากที่นั่งไม่สำเร็จ กำลังลองใหม่" },
        ["El capitán bajó: bajo también"] = { en = "Captain got off, getting off too", zh = "队长已下船 跟着下船", th = "กัปตันลงจากเรือแล้ว ลงตามด้วย" },
        ["Barco del capitán perdido: peleo mientras compra otro"] = { en = "Captain's boat gone, fighting while the captain buys a new one", zh = "队长船已消失 继续战斗 等队长买新船", th = "เรือกัปตันหายไป ต่อสู้ระหว่างรอกัปตันซื้อเรือใหม่" },
        ["Leviathan apareció: fuerzo salir del viaje a la puerta"] = { en = "Leviathan spawned, exiting gate teleport", zh = "利维坦出现 强制退出门传送", th = "ลีวายาธานเกิดแล้ว ออกจากการวาร์ปไปประตู" },
        ["La puerta del Leviathan apareció: me teletransporto"] = { en = "Leviathan gate spawned, teleporting to gate", zh = "利维坦之门出现 传送到门位置", th = "ประตูลีวายาธานเกิดแล้ว กำลังวาร์ปไปประตู" },
        ["Me teletransporto al corazón"] = { en = "Teleporting to heart", zh = "传送到心脏位置", th = "กำลังวาร์ปไปที่หัวใจ" },
        ["Siguiendo al capitán (esperando el corazón)"] = { en = "Following captain (waiting heart)", zh = "跟随队长 (等心脏出现)", th = "กำลังตามกัปตัน (รอหัวใจ)" },
        ["El capitán está a pie, sin objetivo: en espera"] = { en = "Captain is off the boat, no target, standing by", zh = "队长已下船 无目标 待命", th = "กัปตันอยู่นอกเรือ ไม่มีเป้าหมาย ยืนรอ" },
        ["Barco hundido (Y<0)"] = { en = "Boat sank (Y<0)", zh = "船沉了 (Y<0)", th = "เรือจม (Y<0)" },
        ["Barco destruido (vida 0)"] = { en = "Boat destroyed (0 HP)", zh = "船血量为0", th = "เรือถูกทำลาย (พลังชีวิต 0)" },
        ["Barco del capitán inservible"] = { en = "Captain's boat unusable", zh = "队长船不可用", th = "เรือของกัปตันใช้ไม่ได้" },
        ["Barco del capitán desaparecido"] = { en = "Captain's boat gone", zh = "队长船已消失", th = "เรือของกัปตันหายไป" },
        ["Barco desaparecido"] = { en = "Boat gone", zh = "船已消失", th = "เรือหายไป" },
        ["Faltan compañeros en el barco"] = { en = "Teammates missing on board", zh = "船上队员不足", th = "เพื่อนร่วมทีมบนเรือไม่ครบ" },
        ["Capitán muerto"] = { en = "Captain died", zh = "队长死亡", th = "กัปตันตายแล้ว" },
        ["Esperando compañeros: bajo del asiento y vuelvo a subir (anti-atasco)"] = { en = "Waiting for teammates: unseating and reboarding (anti-stuck)", zh = "等队友上船: 下船一次再上来 (防卡住)", th = "รอเพื่อนร่วมทีม: ลงจากที่นั่งแล้วขึ้นใหม่ (กันค้าง)" },
        ["Cerca del vendedor de barcos: compro barco sin reiniciar"] = { en = "Near the boat dealer: buying a boat instead of resetting", zh = "离买船NPC不到5000格 直接买船 不重生", th = "อยู่ใกล้คนขายเรือ: ซื้อเรือแทนการรีเซ็ต" },
        ["Leviathan, puerta o corazón presentes: no reinicio"] = { en = "Leviathan, gate or heart present: not resetting", zh = "利维坦/门/心脏已出现 不重生", th = "มีลีวายาธาน ประตู หรือหัวใจอยู่: ไม่รีเซ็ต" },
        ["Sigo bloqueado, pero hay Leviathan/puerta/corazón: no reinicio"] = { en = "Still stuck but Leviathan/gate/heart present: not resetting", zh = "仍然卡住 但利维坦/门/心脏已出现 不重生", th = "ยังติดค้างแต่มีลีวายาธาน/ประตู/หัวใจอยู่: ไม่รีเซ็ต" },
        ["Asiento fantasma: lo suelto y vuelvo a subir"] = { en = "Phantom seat: releasing it and boarding again", zh = "坐下状态未生效 松开座位 重新上船", th = "ที่นั่งผี: ปล่อยที่นั่งและขึ้นใหม่" },
        ["Sigo bloqueado: reinicio el personaje en Tiki"] = { en = "Still stuck, resetting the character at Tiki", zh = "仍未恢复 重置角色回Tiki", th = "ยังติดค้างอยู่ กำลังรีเซ็ตตัวละครที่ Tiki" },
        ["Corazón presente y sin barco: voy a comprar uno"] = { en = "Heart present but no boat: going to buy one", zh = "心脏已出现但没有船 去买船", th = "มีหัวใจแต่ไม่มีเรือ: กำลังไปซื้อเรือ" },
        ["Reinicio en curso: espero para comprar barco"] = { en = "Character reset in progress, waiting before buying a boat", zh = "正在重置角色 等待后再买船", th = "กำลังรีเซ็ตตัวละคร รอก่อนซื้อเรือ" },
        ["El reinicio en Tiki falló: reintentando"] = { en = "Reset at Tiki failed, retrying", zh = "Tiki 重置失败 正在重试", th = "รีเซ็ตที่ Tiki ล้มเหลว กำลังลองใหม่" },
        ["El reinicio se quedó colgado: lo libero y sigo"] = { en = "Reset got stuck: releasing it and continuing", zh = "重生卡住了 已解除锁定并继续", th = "การรีเซ็ตค้างอยู่ ปลดล็อกและทำต่อ" },
        ["Corazón enganchado: subo al barco en 2 s"] = { en = "Heart hooked, boarding in 2s", zh = "心脏已勾中 等待2秒后上船", th = "เกี่ยวหัวใจได้แล้ว จะขึ้นเรือใน 2 วินาที" },
        ["En el timón: vuelvo en barco en 2 s"] = { en = "At the helm, sailing back in 2s", zh = "已上驾驶座 等待2秒后开船返航", th = "อยู่ที่พวงมาลัย จะแล่นเรือกลับใน 2 วินาที" },
        ["Navegación ocupada: espero antes de comprar barco"] = { en = "Navigation busy: waiting before buying a boat", zh = "导航被占用 稍后再买船", th = "การนำทางถูกใช้งานอยู่: รอก่อนซื้อเรือ" },
        ["Sigo bloqueado: espero antes de volver a reiniciar"] = { en = "Still stuck: waiting before resetting again", zh = "仍然卡住 等待冷却后再重生", th = "ยังติดค้าง: รอก่อนรีเซ็ตอีกครั้ง" },
        ["Enganche: el servidor no respondió al disparo, reintento"] = { en = "Hook: the server did not respond to the shot, retrying", zh = "勾心脏 服务器没有响应发射 重试", th = "เกี่ยว: เซิร์ฟเวอร์ไม่ตอบสนองการยิง กำลังลองใหม่" },
        ["Enganche: el servidor rechazó el disparo (¿recarga?), reintento"] = { en = "Hook: the server rejected the shot (reloading?), retrying", zh = "勾心脏 服务器拒绝发射 (可能在冷却) 重试", th = "เกี่ยว: เซิร์ฟเวอร์ปฏิเสธการยิง (กำลังรีโหลด?) กำลังลองใหม่" },
        ["Navegando la ruta fija a Hydra"] = { en = "Sailing the fixed route to Hydra", zh = "沿固定路线开往 Hydra", th = "กำลังแล่นตามเส้นทางที่กำหนดไป Hydra" },
        ["Llegué al destino Hydra"] = { en = "Reached the Hydra destination", zh = "已到达 Hydra 目的地", th = "ถึงจุดหมาย Hydra แล้ว" },
        ["Remotes del botón Home no disponibles: la navegación sigue detenida"] = { en = "Home Button remotes unavailable: navigation stays stopped", zh = "Home 按钮的远程事件不可用 导航保持暂停", th = "ไม่พบรีโมตของปุ่ม Home: หยุดการนำทางไว้" },
        ["Falló el evento del botón Home: la navegación sigue detenida"] = { en = "Home Button event failed: navigation stays stopped", zh = "Home 按钮事件发送失败 导航保持暂停", th = "ส่งอีเวนต์ปุ่ม Home ไม่สำเร็จ: หยุดการนำทางไว้" },
        ["Falló TeleportToSpawn: la navegación sigue detenida"] = { en = "TeleportToSpawn request failed: navigation stays stopped", zh = "TeleportToSpawn 请求失败 导航保持暂停", th = "คำขอ TeleportToSpawn ล้มเหลว: หยุดการนำทางไว้" },
        ["Botón Home y TeleportToSpawn enviados: confirmando llegada a Tiki"] = { en = "Home Button and TeleportToSpawn sent: confirming arrival at Tiki", zh = "已发送 Home 按钮和 TeleportToSpawn 正在确认是否回到 Tiki", th = "ส่งปุ่ม Home และ TeleportToSpawn แล้ว: กำลังยืนยันว่าถึง Tiki" },
        ["De vuelta en Tiki: navegación bloqueada"] = { en = "Back at Tiki: navigation locked", zh = "已回到 Tiki 导航已锁定", th = "กลับถึง Tiki แล้ว: ล็อกการนำทาง" },
        ["TeleportToSpawn enviado, pero no se confirmó la llegada a Tiki: navegación bloqueada"] = { en = "TeleportToSpawn sent, but arrival at Tiki was not confirmed: navigation stays locked", zh = "已发送 TeleportToSpawn 但未确认回到 Tiki 导航保持锁定", th = "ส่ง TeleportToSpawn แล้วแต่ยืนยันไม่ได้ว่าถึง Tiki: ยังล็อกการนำทาง" },
        ["Corazón enganchado: me detengo y vuelvo a Tiki con el botón Home"] = { en = "Heart hooked: stopping and returning to Tiki with the Home Button", zh = "心脏已勾中 停止移动 用 Home 按钮回 Tiki", th = "เกี่ยวหัวใจได้แล้ว: หยุดเคลื่อนที่และกลับ Tiki ด้วยปุ่ม Home" },
        ["Corazón enganchado: me quedo a bordo para volver en barco"] = { en = "Heart hooked: staying aboard to sail back", zh = "心脏已勾中 留在船上随船返航", th = "เกี่ยวหัวใจได้แล้ว: อยู่บนเรือเพื่อกลับด้วยเรือ" },
        ["En Tiki: espero al corazón y a que vuelva el barco"] = { en = "At Tiki: waiting for the heart and for the boat to return", zh = "已在 Tiki 等待心脏消失和船返回", th = "อยู่ที่ Tiki: รอหัวใจและรอเรือกลับมา" },
        ["Esperando volver a Tiki con el botón Home"] = { en = "Waiting to return to Tiki via the Home Button", zh = "等待通过 Home 按钮回到 Tiki", th = "กำลังรอกลับ Tiki ด้วยปุ่ม Home" },
        ["Fase del corazón terminada: espero el barco en Tiki"] = { en = "Heart phase ended: waiting for the boat at Tiki", zh = "心脏阶段结束 在 Tiki 等船返回", th = "จบช่วงหัวใจแล้ว: รอเรือที่ Tiki" },
        ["El barco volvió a Tiki: sigo con el flujo principal"] = { en = "Boat is back at Tiki: resuming the main flow", zh = "船已回到 Tiki 继续主流程", th = "เรือกลับถึง Tiki แล้ว: ทำงานหลักต่อ" },
        ["El barco no volvió a Tiki a tiempo: compro otro y sigo"] = { en = "Boat did not return to Tiki in time: buying another and continuing", zh = "船没有按时回到 Tiki 重新买船后继续主流程", th = "เรือไม่กลับถึง Tiki ทันเวลา: ซื้อใหม่แล้วทำงานต่อ" },
        ["Farmeo en solitario: solo objetivos seleccionados"] = { en = "Solo farm: selected targets only", zh = "单人刷海 只打已选择的目标", th = "ฟาร์มเดี่ยว: เฉพาะเป้าหมายที่เลือก" },
        ["Corazón desaparecido: voy al muelle a comprar barco"] = { en = "Heart gone, going to the dock to buy a boat", zh = "心脏已消失 前往码头买船", th = "หัวใจหายไป กำลังไปท่าเรือเพื่อซื้อเรือ" },
    }
    local StatusPatterns = {
        { es = "Personaje bloqueado en el sitio ({1}): lo libero", en = "Character stuck in place ({1}): freeing it", zh = "人物卡在原地 ({1}) 正在解卡", nested = false, th = "ตัวละครติดอยู่กับที่ ({1}): กำลังปลด" },
        { es = "Personaje bloqueado en el sitio ({1}): teletransporte forzado", en = "Character stuck in place ({1}): forcing a teleport", zh = "人物卡在原地 ({1}) 强制传送解卡", nested = false, th = "ตัวละครติดอยู่กับที่ ({1}): บังคับวาร์ป" },
        { es = "Siguiendo: el barco del capitán está a más de {1} — no lo persigo", en = "Following: captain's boat is over {1} away - not chasing it", zh = "跟随 队长船超出{1} 不追", nested = false, th = "กำลังตาม: เรือของกัปตันอยู่ห่างเกิน {1} - ไม่ไล่ตาม" },
        { es = "Volviendo a Tiki: corazón a {1} — voy justo debajo del corazón", en = "Returning, heart {1} away, moving under heart", zh = "回Tiki 心脏离船 {1} 开向心脏正下方", nested = false, th = "กำลังกลับ หัวใจห่าง {1} กำลังไปใต้หัวใจ" },
        { es = "Enganche: espero el resultado (disparo {1}, esperando {2} s)", en = "Hook: waiting after shot ({1} fired, {2}s)", zh = "勾心脏 发射后等待判断 (第{1}发 已等 {2} 秒)", nested = false, th = "เกี่ยว: รอผลหลังยิง (ยิงไป {1} นัด, {2} วินาที)" },
        { es = "Abriendo la puerta del Leviathan (intento {1}, cada 10 s)", en = "Opening Leviathan gate (attempt {1}, every 10s)", zh = "开启利维坦之门 第{1}次尝试 (每10秒一次)", nested = false, th = "กำลังเปิดประตูลีวายาธาน (ครั้งที่ {1}, ทุก 10 วินาที)" },
        { es = "Esperando el corazón: me teletransporto (llevo {1} s)", en = "Waiting for the heart, teleporting to it ({1}s)", zh = "等待心脏 传送至心脏位置 (已等 {1} 秒)", nested = false, th = "กำลังรอหัวใจ วาร์ปไปที่หัวใจ ({1} วินาที)" },
        { es = "Compañero lejos, recompra en espera: aguardo ({1} s)", en = "Teammate far, rebuy on cooldown, waiting ({1}s)", zh = "最近队员过远 重买冷却中 等待队友 ({1} 秒)", nested = false, th = "เพื่อนร่วมทีมห่าง ซื้อใหม่ติดคูลดาวน์ รออยู่ ({1} วินาที)" },
        { es = "Esperando a que el corazón desaparezca (llevo {1} s)", en = "Waiting for heart to vanish ({1}s)", zh = "等待心脏消失 (已等 {1} 秒)", nested = false, th = "กำลังรอให้หัวใจหายไป ({1} วินาที)" },
        { es = "[Auto Leviathan] Soborno disponible - progreso {1}/5", en = "[Auto Leviathan] Bribe ready - progress {1}/5", zh = "[Auto Leviathan] 贿赂CD已好 进度 {1}/5", nested = false, th = "[Auto Leviathan] สินบนพร้อม - ความคืบหน้า {1}/5" },
        { es = "El corazón apareció: engancho en 5 s (llevo {1} s)", en = "Heart spawned, hooking in 5s ({1}s)", zh = "心脏已出现 等待5秒后勾心脏 (已等 {1} 秒)", nested = false, th = "หัวใจเกิดแล้ว จะเกี่ยวใน 5 วินาที ({1} วินาที)" },
        { es = "Enganche: navego a X+300 del corazón (intento {1})", en = "Hook: sailing to heart X+300 (attempt {1})", zh = "勾心脏 开船前往心脏X+300位置 (第{1}次尝试)", nested = false, th = "เกี่ยว: แล่นเรือไปที่หัวใจ X+300 (ครั้งที่ {1})" },
        { es = "Enganche: navegando a X+300 del corazón (dist {1})", en = "Hook: sailing to heart X+300 (dist {1})", zh = "勾心脏 开船前往心脏X+300 (距离 {1})", nested = false, th = "เกี่ยว: แล่นเรือไปที่หัวใจ X+300 (ระยะ {1})" },
        { es = "Volviendo a Tiki: corazón a {1} del barco, cancelo", en = "Returning, heart {1} from boat, aborting", zh = "回Tiki 心脏离船 {1} 中断航程", nested = false, th = "กำลังกลับ หัวใจห่างจากเรือ {1} ยกเลิก" },
        { es = "Siguiendo: pruebo el asiento {1} (cambio cada {2} s)", en = "Following, trying seat {1} (rotating every {2}s)", zh = "跟随 尝试上船 {1} 座位 (每 {2} 秒换下一个)", nested = false, th = "กำลังตาม ลองที่นั่ง {1} (สลับทุก {2} วินาที)" },
        { es = "Siguiendo: asiento {1} ocupado por otro jugador, pruebo otro", en = "Following: seat {1} taken by another player, trying the next one", zh = "跟随 {1} 座位被别人坐了 立刻停止等待 换下一个座位", nested = false, th = "กำลังตาม: ที่นั่ง {1} ถูกผู้เล่นอื่นนั่งแล้ว หยุดรอทันทีและลองที่นั่งถัดไป" },
        { es = "Enganche: apunto la proa al corazón (intento {1})", en = "Hook: aiming bow at heart (attempt {1})", zh = "勾心脏 调整船头对准心脏 (第{1}次尝试)", nested = false, th = "เกี่ยว: หันหัวเรือไปที่หัวใจ (ครั้งที่ {1})" },
        { es = "Enganche: bajo al asiento del arpón (intento {1})", en = "Hook: unseating to harpoon seat (attempt {1})", zh = "勾心脏 下船上鱼叉座 (第{1}次尝试)", nested = false, th = "เกี่ยว: ลงจากที่นั่งไปที่นั่งฉมวก (ครั้งที่ {1})" },
        { es = "Esperando a que aparezca el corazón (llevo {1} s)", en = "Waiting for heart ({1}s)", zh = "等待心脏出现 (已等 {1} 秒)", nested = false, th = "กำลังรอหัวใจ ({1} วินาที)" },
        { es = "Buscando al Leviathan: navegando (llevo {1} s)", en = "Hunting Leviathan, sailing ({1}s)", zh = "寻找利维坦 开船航行中 (已航行 {1} 秒)", nested = false, th = "กำลังล่าลีวายาธาน แล่นเรืออยู่ ({1} วินาที)" },
        { es = "Barco a más de {1}, lo abandono y compro otro", en = "Boat is over {1} away, abandoning it and buying another", zh = "船超出{1} 放弃旧船 重新买船", nested = false, th = "เรืออยู่ห่างเกิน {1} ทิ้งเรือและซื้อใหม่" },
        { es = "Enganche: disparo el arpón nº {1} (ángulo {2}°)", en = "Hook: firing harpoon {1} (angle {2}°)", zh = "勾心脏 发射鱼叉第{1}次 (角度 {2}°)", nested = false, th = "เกี่ยว: ยิงฉมวกนัดที่ {1} (มุม {2}°)" },
        { es = "En espera en el barco (capitán {1} al timón)", en = "On standby (captain {1} at helm)", zh = "在船上待命 (队长 {1} 在驾驶)", nested = false, th = "ยืนรออยู่ (กัปตัน {1} อยู่ที่พวงมาลัย)" },
        { es = "{1}: reiniciando en Tiki para comprar barco", en = "{1}: resetting to Tiki to buy a boat", zh = "{1} 重置回Tiki买船", nested = true, th = "{1}: รีเซ็ตไป Tiki เพื่อซื้อเรือ" },
        { es = "{1}: esperando a terminar el evento marino", en = "{1}: waiting to finish the sea event", zh = "{1} 等待打完海上事件", nested = true, th = "{1}: รอให้อีเวนต์ทะเลจบ" },
        { es = "Volviendo a Tiki (dist {1}, navegando {2} s)", en = "Returning to Tiki (dist {1}, {2}s sailed)", zh = "回Tiki 自动巡航中 (距离 {1} 已航 {2} 秒)", nested = false, th = "กำลังกลับไป Tiki (ระยะ {1}, แล่นมา {2} วินาที)" },
        { es = "Soborno incompleto ({1}/5): soborno ahora", en = "Bribe incomplete ({1}/5), bribing now", zh = "间谍贿赂未完成 ({1}/5) 立即贿赂", nested = false, th = "สินบนยังไม่ครบ ({1}/5) กำลังให้สินบนตอนนี้" },
        { es = "Farmeo marino: patrullando (llevo {1} s)", en = "Farming event, cruising ({1}s)", zh = "刷海上事件 开船巡海中 (已刷 {1} 秒)", nested = false, th = "กำลังฟาร์มอีเวนต์ ล่องเรืออยู่ ({1} วินาที)" },
        { es = "El Leviathan apareció: ataco en {1} s", en = "Leviathan spawned, attacking in {1}s", zh = "利维坦出现 等待{1}秒后攻击", nested = false, th = "ลีวายาธานเกิดแล้ว จะโจมตีใน {1} วินาที" },
        { es = "Enganche: subo al timón (intento {1})", en = "Hook: boarding helm (attempt {1})", zh = "勾心脏 上驾驶座 (第{1}次尝试)", nested = false, th = "เกี่ยว: ขึ้นไปที่พวงมาลัย (ครั้งที่ {1})" },
        { es = "Esperando compañeros a bordo ({1}/4)", en = "Waiting for teammates ({1}/4)", zh = "等待队友上船 ({1}/4)", nested = false, th = "กำลังรอเพื่อนร่วมทีม ({1}/4)" },
        { es = "Sobornando al espía (intento {1}/4)", en = "Bribing the spy (attempt {1}/4)", zh = "贿赂间谍 (第{1}/4次)", nested = false, th = "กำลังให้สินบนสายลับ (ครั้งที่ {1}/4)" },
        { es = "Atacando al Leviathan: {1} - vida {2}", en = "Attacking the Leviathan: {1} - HP {2}", zh = "攻击利维坦: {1} 血量 {2}", nested = false, th = "กำลังโจมตีลีวายาธาน: {1} - พลังชีวิต {2}" },
        { es = "Vida baja: subo a evadir ({1})", en = "Low HP, flying to dodge ({1})", zh = "自身低血量 上飞悬空躲避 ({1})", nested = false, th = "พลังชีวิตต่ำ บินหนี ({1})" },
        { es = "Farmeo marino: {1} (llevo {2} s)", en = "Farming sea event: {1} ({2}s)", zh = "刷海上事件: {1} (已打 {2} 秒)", nested = false, th = "กำลังฟาร์มอีเวนต์ทะเล: {1} ({2} วินาที)" },
        { es = "Evento marino derrotado: {1}", en = "Sea event defeated: {1}", zh = "海上事件已击败: {1}", nested = false, th = "กำจัดอีเวนต์ทะเลแล้ว: {1}" },
        { es = "Mientras espero, farmeo: {1}", en = "Farming event while waiting: {1}", zh = "等待队友期间 刷海上事件: {1}", nested = false, th = "ฟาร์มอีเวนต์ระหว่างรอ: {1}" },
        { es = "Corazón enganchado (Y={1})", en = "Heart hooked (Y={1})", zh = "心脏已勾中 (Y={1})", nested = false, th = "เกี่ยวหัวใจได้แล้ว (Y={1})" },
        { es = "Atacando al Leviathan: {1}", en = "Attacking the Leviathan: {1}", zh = "攻击利维坦: {1}", nested = false, th = "กำลังโจมตีลีวายาธาน: {1}" },
        { es = "Receta no encontrada: {1}", en = "Recipe not found: {1}", zh = "配方不存在: {1}", nested = false, th = "ไม่พบสูตร: {1}" },
        { es = "Falta progreso {1} ({2}/{3})", en = "Missing progress {1} ({2}/{3})", zh = "进度缺 {1} ({2}/{3})", nested = false, th = "ความคืบหน้าขาด {1} ({2}/{3})" },
        { es = "De caza: farmeo {1}", en = "Farming event while hunting: {1}", zh = "寻找利维坦途中 刷海上事件: {1}", nested = false, th = "ฟาร์มอีเวนต์ระหว่างล่า: {1}" },
        { es = "{1}: fabricado", en = "{1}: crafted", zh = "{1}: 已制作", nested = false, th = "{1}: คราฟต์แล้ว" },
        { es = "Falta {1} ({2}/{3})", en = "Missing {1} ({2}/{3})", zh = "缺 {1} ({2}/{3})", nested = false, th = "ขาด {1} ({2}/{3})" },
        { es = "Enganche: espero la recarga del arpón (intento {1})", en = "Hook: waiting for the harpoon to reload (attempt {1})", zh = "勾心脏 等待鱼叉冷却 (第{1}次尝试)", nested = false, th = "เกี่ยว: รอฉมวกรีโหลด (ครั้งที่ {1})" },
        { es = "El capitán sigue al timón: bajo a farmear {1}", en = "Captain still at the helm: getting off to farm {1}", zh = "队长仍在驾驶 下船去刷 {1}", nested = false, th = "กัปตันยังขับเรืออยู่: ลงไปฟาร์ม {1}" },
        { es = "Error al fijar el punto de aparición en Tiki: {1}", en = "Tiki spawn setup error: {1}", zh = "设置 Tiki 重生点出错: {1}", nested = false, th = "ตั้งจุดเกิด Tiki ผิดพลาด: {1}" },
    }
    local function EscapePattern(text)
        return (text:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
    end
    local function CompileStatusPattern(template)
        local parts, i = {}, 1
        while true do
            local a, b = template:find("{%d+}", i)
            if not a then
                parts[#parts + 1] = template:sub(i)
                break
            end
            parts[#parts + 1] = template:sub(i, a - 1)
            i = b + 1
        end
        local pattern = "^" .. EscapePattern(parts[1])
        for k = 2, #parts do
            pattern = pattern .. "(.-)" .. EscapePattern(parts[k])
        end
        return pattern .. "$", #parts - 1
    end
    for _, item in ipairs(StatusPatterns) do
        item.pattern, item.slots = CompileStatusPattern(item.es)
    end
    local function TranslateStatic(text, code)
        local entry = StatusStatic[text]
        if entry then
            return entry[code] or entry.en or text
        end
        return text
    end
    local function FillTemplate(template, caps, code, nested)
        local out = template
        for k = 1, #caps do
            local value = caps[k] or ""
            if nested then
                value = TranslateStatic(value, code)
            end
            out = out:gsub("{%d+}", function()
                return value
            end, 1)
        end
        return out
    end
    local StatusCache, StatusCacheCount = {}, 0
    local STATUS_CACHE_MAX = 400
    local function CurrentCode()
        if LanguageCode then
            return LanguageCode()
        end
        return "en"
    end
    local function TranslateStatus(text)
        if text == nil or text == "" then
            return text
        end
        local code = CurrentCode()
        if code == "es" then
            return text
        end
        local cached = StatusCache[text]
        if cached then
            return cached
        end
        local result = TranslateStatic(text, code)
        if result == text then
            for _, item in ipairs(StatusPatterns) do
                local caps = { text:match(item.pattern) }
                if caps[1] ~= nil then
                    result = FillTemplate(item[code] or item.en, caps, code, item.nested)
                    break
                end
            end
        end
        if StatusCacheCount >= STATUS_CACHE_MAX then
            StatusCache, StatusCacheCount = {}, 0
        end
        StatusCache[text] = result
        StatusCacheCount = StatusCacheCount + 1
        return result
    end
    local LastStatusRaw = nil
    local function SetStatus(s)
        LastStatusRaw = s
        local prefix = ""
        if StatusPrefix ~= "" then
            prefix = T("status.prefix.follow") .. " "
        end
        StatusText = prefix .. TranslateStatus(s)
    end
    _G.RJR_RefreshStatus = function()
        if LastStatusRaw then
            SetStatus(LastStatusRaw)
        end
    end
    return TranslateStatus, SetStatus
end)(_G.RJR_LanguageCode)
local ConfigFolder = "MangoJuiceHub"
ConfigUser = tostring(LocalPlayer and LocalPlayer.Name or "default"):gsub("[^%w_%-]", "_")
local ConfigFile = ConfigFolder .. "/" .. ConfigUser .. "_leviathan_config.json"
local ConfigLegacyFile = ConfigFolder .. "/leviathan_config.json"
local ConfigKeys = {
    "Mode",
    "SilentAim",
    "Language",
    "FollowTarget",
    "SelectWeapon",
    "SkillMelee",
    "SkillSword",
    "SkillFruit",
    "FruitM1",
    "SkillGun",
    "FastAttack",
    "DragonGunFarm",
    "DragonGunLeviathan",
    "RemoveFog",
    "AutoFastMode",
    "FPSBoost",
    "AutoBuso",
    "AutoKen",
    "AutoV3",
    "AutoV4",
    "BoatSpeed",
    "BoatHeight",
    "PlayerTweenSpeed",
    "ReturnMode",
    "LeviathanDestination",
    "IgniteLantern",
    "CruiseReturn",
    "AutoCraftScrolls",
    "CraftQuality",
    "AutoUnlockMythical",
    "AutoEnchantOnHeart",
    "EnchantWeaponType",
    "EnchantWeaponName",
    "EnchantWanted",
    "AutoRandomFruit",
    "AutoStoreFruits",
    "WebhookSendFruit",
    "HuntFightEvents",
    "SoloSeaFarm",
    "SoloSeaBoat",
    "RespawnRebuy",
    "HuntSelectEvents",
    "WebhookURL",
    "WebhookUsername",
    "AutoWebhook",
    "WebhookInterval",
    "WebhookSendProgress",
    "WebhookSendBribeReady",
    "WebhookSendLeviathan",
    "WebhookSendHeartSpawn",
    "WebhookSendHeartGot",
    "WebhookSendLowPlayers",
    "WebhookSendHeartGain",
    "WebhookSendScrollGain",
    "WebhookSendEnchantResult",
    "ShowInfoUI",
}
function EnsureConfigFolder()
    if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
        if not isfolder(ConfigFolder) then
            makefolder(ConfigFolder)
        end
        return true
    end
    return false
end
local function DeepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for k, v in pairs(value) do
        copy[k] = DeepCopy(v)
    end
    return copy
end
local function SaveConfig()
    if not EnsureConfigFolder() then
        return
    end
    if typeof(writefile) ~= "function" then
        return
    end
    local data = {}
    for _, key in ipairs(ConfigKeys) do
        if _G[key] ~= nil then
            data[key] = DeepCopy(_G[key])
        end
    end
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(data)
    end)
    if ok then
        pcall(function()
            writefile(ConfigFile, encoded)
        end)
    end
end
local function ReadConfigFile(path)
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then
        return false
    end
    if not isfile(path) then
        return false
    end
    local ok, raw = pcall(readfile, path)
    if not (ok and type(raw) == "string" and raw ~= "") then
        return false
    end
    local okDecode, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not (okDecode and type(data) == "table") then
        return false
    end
    for _, key in ipairs(ConfigKeys) do
        if data[key] ~= nil then
            _G[key] = data[key]
        end
    end
    return true
end
function LoadConfig()
    if ReadConfigFile(ConfigFile) then
        return
    end
    if not ReadConfigFile(ConfigLegacyFile) then
        return
    end
    SaveConfig()
    pcall(function()
        if typeof(isfile) == "function" and typeof(delfile) == "function"
            and isfile(ConfigFile) and isfile(ConfigLegacyFile) then
            delfile(ConfigLegacyFile)
        end
    end)
end
LoadConfig()
do
    local function TravelNumber(value, fallback, minimum, maximum)
        return math.clamp(tonumber(value) or fallback, minimum, maximum)
    end
    _G.BoatSpeed = TravelNumber(_G.BoatSpeed, 180, 50, 500)
    _G.BoatHeight = TravelNumber(_G.BoatHeight, _G.BoatLockY or 100, 30, 500)
    _G.PlayerTweenSpeed = TravelNumber(_G.PlayerTweenSpeed, 185, 50, 500)
    _G.BoatLockY = _G.BoatHeight
end
do
    local vu = game:GetService("VirtualUser")
    AntiAFKConn = LocalPlayer.Idled:Connect(function()
        vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    end)
end
do
    local function ApplySimulationRadius()
        local ok = pcall(function()
            if type(sethiddenproperty) == "function" then
                sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
            else
                LocalPlayer.SimulationRadius = math.huge
            end
        end)
        if not ok then
            pcall(function()
                LocalPlayer.SimulationRadius = math.huge
            end)
        end
    end
    ApplySimulationRadius()
    task.spawn(function()
        while task.wait(1) do
            ApplySimulationRadius()
        end
    end)
end
task.spawn(function()
    while true do
        pcall(function()
            local rocks = workspace:FindFirstChild("Rocks")
            if rocks then
                rocks:Destroy()
                print("[Leviathan] workspace.Rocks eliminado")
            end
        end)
        task.wait(0.5)
    end
end)
if Character == nil then
    Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    HD = Character:FindFirstChild("Humanoid") or Character:WaitForChild("Humanoid")
    HRP = Character:FindFirstChild("HumanoidRootPart") or Character:WaitForChild("HumanoidRootPart")
end
local function GetCharacterParts()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil, nil
    end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end
local CharPartCache = setmetatable({}, { __mode = "k" })
local function SetCharCollide(char, on)
    if not char then
        return
    end
    local entry = CharPartCache[char]
    local now = os.clock()
    if not entry or now - entry.at > 1 then
        local list = {}
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                list[#list + 1] = p
            end
        end
        entry = { at = now, list = list }
        CharPartCache[char] = entry
    end
    for _, p in ipairs(entry.list) do
        if p.CanCollide ~= on and p.Parent then
            p.CanCollide = on
        end
    end
end
local NoclipOn = false
local LastNoclipApply = 0
local function NoClip(v)
    if not Character or not HRP or not HD or HD.Health <= 0 then
        return
    end
    if v then
        if NoclipOn and os.clock() - LastNoclipApply < 0.5 then
            return
        end
        NoclipOn = true
        LastNoclipApply = os.clock()
        SetCharCollide(Character, false)
    else
        NoclipOn = false
        SetCharCollide(Character, true)
    end
end
local Tweening = false
local TWEEN_PART_NAME = "OptimizedTweenPart"
local HoldCFrame = nil
local LiveHoldFn = nil
local TpActive = false
local TpSerial = 0
function GetTweenPart()
    local part = workspace:FindFirstChild(TWEEN_PART_NAME)
    if part and part:IsA("BasePart") then
        return part
    end
    part = Instance.new("Part")
    part.Name = TWEEN_PART_NAME
    part.Size = Vector3.new(1, 1, 1)
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Massless = true
    part.Transparency = 1
    part.Parent = workspace
    return part
end
function SeatAttached(hum, hrp)
    local seat = hum and hum.SeatPart
    if not seat or not seat.Parent then
        return false
    end
    local char = hum.Parent
    local Weld = seat:FindFirstChild("SeatWeld")
    local p1 = Weld and Weld.Part1
    if p1 and char and p1:IsDescendantOf(char) then
        return true
    end
    if not hrp and char then
        hrp = char:FindFirstChild("HumanoidRootPart")
    end
    return hrp ~= nil and (hrp.Position - seat.Position).Magnitude <= 5
end
local function StandUpFromSeat(seat, hum, hrp)
    local char = LocalPlayer.Character
    if not hum then
        return false
    end
    if seat then
        pcall(function()
            local Weld = seat:FindFirstChild("SeatWeld")
            local p1 = Weld and Weld.Part1
            if Weld and ((not p1) or (p1:IsA("BasePart") and char and p1:IsDescendantOf(char))) then
                Weld:Destroy()
            end
        end)
        pcall(function()
            for _, d in ipairs(seat:GetDescendants()) do
                if d:IsA("Weld") or d:IsA("WeldConstraint") then
                    local p0, p1 = d.Part0, d.Part1
                    if char and ((p0 and p0:IsDescendantOf(char)) or (p1 and p1:IsDescendantOf(char))) then
                        d:Destroy()
                    end
                end
            end
        end)
        local SeatRoot = seat.Parent
        if SeatRoot and SeatRoot ~= workspace then
            pcall(function()
                for _, d in ipairs(SeatRoot:GetDescendants()) do
                    if d:IsA("Weld") or d:IsA("WeldConstraint") then
                        local p0, p1 = d.Part0, d.Part1
                        if char and ((p0 and p0:IsDescendantOf(char)) or (p1 and p1:IsDescendantOf(char))) then
                            d:Destroy()
                        end
                    end
                end
            end)
        end
    end
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("Weld") or d:IsA("WeldConstraint") then
                local p0, p1 = d.Part0, d.Part1
                local IsSeatWeld = d.Name == "SeatWeld"
                    or (p0 ~= nil and p0:IsA("Seat"))
                    or (p1 ~= nil and p1:IsA("Seat"))
                if IsSeatWeld then
                    pcall(function()
                        d:Destroy()
                    end)
                end
            end
        end
    end
    pcall(function()
        hum.Sit = false
        hum.PlatformStand = false
        hum.Jump = true
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end)
    if hrp then
        pcall(function()
            hrp.Anchored = false
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            local lifted = hrp.CFrame + Vector3.new(0, 25, 0)
            if lifted.Position.Y < WATER_HOLD_Y then
                lifted = lifted + Vector3.new(0, WATER_HOLD_Y - lifted.Position.Y, 0)
            end
            hrp.CFrame = lifted
            if _G.AutoLeviathanFull then
                HoldCFrame = lifted
            end
        end)
    end
    return true
end
local function _tp(targetPos, abortCheck, allowNavigationOwner)
    if NavigationOwner and not allowNavigationOwner then
        return false
    end
    local startChar = LocalPlayer.Character
    local myHRP = select(2, GetCharacterParts())
    if not myHRP then
        return false
    end
    if _G.StopTween then
        return false
    end
    local targetCFrame, liveTarget
    if typeof(targetPos) == "function" then
        targetCFrame = targetPos()
        if not targetCFrame then
            return false
        end
        liveTarget = targetPos
    elseif typeof(targetPos) == "Vector3" then
        targetCFrame = CFrame.new(targetPos)
    elseif typeof(targetPos) == "CFrame" then
        targetCFrame = targetPos
    elseif typeof(targetPos) == "Instance" and targetPos:IsA("BasePart") then
        targetCFrame = targetPos.CFrame
    else
        return false
    end
    if targetCFrame.Position.Y < 0 then
        return false
    end
    HoldCFrame = nil
    LiveHoldFn = nil
    TpSerial = TpSerial + 1
    local mySerial = TpSerial
    if not liveTarget then
        local h2 = select(2, GetCharacterParts())
        if not h2 then
            return false
        end
        myHRP = h2
    end
    local SeatNearTarget = function(seat)
        if not seat or not seat.Parent then
            return false
        end
        local tgt
        if liveTarget then
            local ok, cf = pcall(liveTarget)
            tgt = ok and cf or nil
        else
            tgt = targetCFrame
        end
        if not tgt then
            return false
        end
        return (seat.Position - tgt.Position).Magnitude <= 40
    end
    local _, _, humPre = GetCharacterParts()
    if humPre and humPre.SeatPart and SeatAttached(humPre) and SeatNearTarget(humPre.SeatPart) then
        return true
    end
    local _, _, humS = GetCharacterParts()
    if humS and (humS.Sit or SeatAttached(humS)) then
        StandUpFromSeat(humS.SeatPart, humS, myHRP)
        task.wait(0.2)
        HoldCFrame = nil
    end
    local part = GetTweenPart()
    part.CFrame = myHRP.CFrame
    NoClip(true)
    local tweenSpeed = _G.PlayerTweenSpeed or 185
    if CurrentTween then
        pcall(function()
            CurrentTween:Cancel()
        end)
        CurrentTween = nil
    end
    local tween = nil
    if not liveTarget then
        local distance = (targetCFrame.Position - myHRP.Position).Magnitude
        local duration = math.max(distance / tweenSpeed, 0.05)
        tween = TweenService:Create(part,
            TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
            { CFrame = targetCFrame })
        CurrentTween = tween
    end
    Tweening = true
    TpActive = true
    local aborted = false
    local arrived = false
    local seatedStop = false
    local nextAbortAt = 0
    local connection
    connection = RunService.Stepped:Connect(function(_, deltaTime)
        local dt = deltaTime or (1 / 60)
        if (NavigationOwner and not allowNavigationOwner) or TpSerial ~= mySerial or _G.StopTween then
            aborted = true
            if tween then tween:Cancel() end
            return
        end
        local curChar = LocalPlayer.Character
        local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
        local curHRP = select(2, GetCharacterParts())
        if not curHRP or curChar ~= startChar or not curHum or curHum.Health <= 0 then
            aborted = true
            if tween then
                tween:Cancel()
            end
        else
            if not seatedStop and SeatAttached(curHum, curHRP) then
                seatedStop = true
                arrived = true
                if tween then
                    tween:Cancel()
                end
            end
            if not seatedStop then
                if liveTarget then
                    local okT, tgt = pcall(liveTarget)
                    if not okT then
                        tgt = nil
                    end
                    if tgt and tgt.Position.Y < 0 then
                        aborted = true
                        if tween then
                            tween:Cancel()
                        end
                    elseif tgt then
                        local cur = part.Position
                        local delta = tgt.Position - cur
                        local dist = delta.Magnitude
                        if dist <= 5 then
                            arrived = true
                        else
                            part.CFrame = CFrame.new(cur + delta.Unit * math.min(dist, tweenSpeed * dt))
                                * (part.CFrame - part.CFrame.Position)
                        end
                    end
                end
                if not aborted then
                    curHRP.CFrame = part.CFrame
                    curHRP.AssemblyLinearVelocity = Vector3.zero
                    SetCharCollide(curChar, false)
                end
            end
        end
        if abortCheck and not aborted then
            local now = tick()
            if now >= nextAbortAt then
                nextAbortAt = now + 0.1
                local ok, stop = pcall(abortCheck)
                if ok and stop then
                    aborted = true
                    if tween then
                        tween:Cancel()
                    end
                end
            end
        end
    end)
    pcall(function()
        if liveTarget then
            local timeout = tick()
                + math.max(8, (targetCFrame.Position - myHRP.Position).Magnitude / tweenSpeed + 8)
            repeat
                task.wait()
            until arrived or aborted or tick() > timeout
        elseif tween then
            tween:Play()
            repeat
                task.wait()
                if seatedStop or aborted then
                    break
                end
            until tween.PlaybackState ~= Enum.PlaybackState.Playing
        end
    end)
    pcall(function()
        connection:Disconnect()
    end)
    if tween and CurrentTween == tween then
        CurrentTween = nil
    end
    if tween and not seatedStop and tween.PlaybackState ~= Enum.PlaybackState.Completed then
        aborted = true
    end
    if TpSerial ~= mySerial then
        aborted = true
    else
        Tweening = false
        TpActive = false
    end
    if not aborted and not seatedStop then
        if liveTarget then
            LiveHoldFn = liveTarget
            HoldCFrame = nil
        else
            LiveHoldFn = nil
            HoldCFrame = targetCFrame
        end
    end
    return not aborted
end
function HoverSpeedNow()
    return _G.PlayerTweenSpeed or 185
end
local function ClearHover()
    HoldCFrame = nil
    LiveHoldFn = nil
end
_G.RJR_ClearHover = ClearHover
_G.RJR_HoverState = function()
    return HoldCFrame, LiveHoldFn ~= nil, AttackModel, TpActive
end
WATER_TRIGGER_Y = 3
WATER_MIN_Y = 15
WATER_HOLD_Y = 60
function AboveWater(cf)
    if cf and cf.Position.Y < WATER_MIN_Y then
        return cf + Vector3.new(0, WATER_MIN_Y - cf.Position.Y, 0)
    end
    return cf
end
function ReleaseFightHold(standFn)
    if standFn and LiveHoldFn ~= standFn and AttackStandFn ~= standFn then
        return
    end
    AttackModel, AttackStandFn, FightTarget = nil, nil, nil
    LiveHoldFn = nil
    local _, hrp = GetCharacterParts()
    if hrp then
        HoldCFrame = CFrame.new(hrp.Position.X, math.max(hrp.Position.Y, WATER_HOLD_Y), hrp.Position.Z)
            * (hrp.CFrame - hrp.CFrame.Position)
    else
        HoldCFrame = nil
    end
end
RunService.Heartbeat:Connect(function(dt)
    if _G.StopTween or NavigationOwner == "set-spawn" or NavigationOwner == "home-return" then
        return
    end
    local _, hrp, hum = GetCharacterParts()
    if not hrp then
        return
    end
    if hum and SeatAttached(hum, hrp) then
        return
    end
    if TpActive then
        return
    end
    if CurrentTween and CurrentTween.PlaybackState == Enum.PlaybackState.Playing then
        return
    end
    local goal = nil
    local hadSource = false
    if AttackModel then
        if not AttackModel.Parent then
            AttackModel, AttackStandFn = nil, nil
        else
            hadSource = true
            local ok, cf = pcall(AttackStandFn)
            if ok and cf then
                goal = AboveWater(cf)
                if FightTarget then
                    FightTarget.CF = goal
                    FightTarget.At = os.clock()
                end
            end
        end
    end
    if not goal and LiveHoldFn then
        hadSource = true
        local ok, cf = pcall(LiveHoldFn)
        if ok and cf then
            goal = AboveWater(cf)
        end
    end
    if not goal and HoldCFrame then
        goal = AboveWater(HoldCFrame)
    end
    if not goal and _G.AutoLeviathanFull and hum and hum.Health > 0 then
        local y = hrp.Position.Y
        local inWater = hum:GetState() == Enum.HumanoidStateType.Swimming
            or (y < WATER_TRIGGER_Y and hum.FloorMaterial == Enum.Material.Air)
        if inWater or hadSource then
            local holdY = inWater and math.max(y, WATER_HOLD_Y) or y
            goal = CFrame.new(hrp.Position.X, holdY, hrp.Position.Z) * (hrp.CFrame - hrp.CFrame.Position)
            HoldCFrame = goal
        end
    end
    if not goal then
        return
    end
    if not LiveHoldFn then
        HoldCFrame = goal
    end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    SetCharCollide(LocalPlayer.Character, false)
    local dist = (goal.Position - hrp.Position).Magnitude
    if dist <= 3 then
        hrp.CFrame = goal
    else
        local step = math.min(dist, HoverSpeedNow() * (dt or (1 / 60)))
        hrp.CFrame = hrp.CFrame:Lerp(goal, step / dist)
    end
end)
do
    local WaterPad = nil
    local WATER_SURFACE_Y = 0
    RunService.Heartbeat:Connect(function()
        local _, hrp, hum = GetCharacterParts()
        if not _G.AutoLeviathanFull or not hrp or not hum or hum.Health <= 0 then
            if WaterPad then
                WaterPad.CanCollide = false
            end
            return
        end
        if not WaterPad or not WaterPad.Parent then
            WaterPad = Instance.new("Part")
            WaterPad.Name = "RJR_WaterPad"
            WaterPad.Size = Vector3.new(30, 2, 30)
            WaterPad.Anchored = true
            WaterPad.CanTouch = false
            WaterPad.CastShadow = false
            WaterPad.Transparency = 1
            WaterPad.Parent = workspace
        end
        local pos = hrp.Position
        local seated = SeatAttached(hum, hrp)
        WaterPad.CFrame = CFrame.new(pos.X, WATER_SURFACE_Y - 1, pos.Z)
        WaterPad.CanCollide = (not seated) and pos.Y <= WATER_SURFACE_Y + WATER_MIN_Y
        if not seated and not TpActive and pos.Y < WATER_SURFACE_Y - 3 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = CFrame.new(pos.X, WATER_MIN_Y, pos.Z) * (hrp.CFrame - hrp.CFrame.Position)
            if not HoldCFrame and not LiveHoldFn and not AttackModel then
                HoldCFrame = hrp.CFrame
            end
        end
    end)
end
local function StopTweenAll()
    _G.StopTween = true
    TpSerial = TpSerial + 1
    if CurrentTween then
        pcall(function()
            CurrentTween:Cancel()
        end)
        CurrentTween = nil
    end
    Tweening = false
    TpActive = false
    NoClip(false)
    ClearHover()
    task.defer(function()
        task.wait(0.1)
        _G.StopTween = false
    end)
end
do
local SeatPhantomState = {
    since = setmetatable({}, { __mode = "k" }),
    grace = 2,
}
local function SeatTakenByOther(seat, hum)
    local Occupant = seat.Occupant
    if Occupant ~= nil and Occupant ~= hum then
        return true
    end
    local Weld = seat:FindFirstChild("SeatWeld")
    if Weld then
        local p1 = Weld.Part1
        if p1 and p1:IsA("BasePart") then
            local owner = p1:FindFirstAncestorWhichIsA("Model")
            local otherHum = owner and owner:FindFirstChildOfClass("Humanoid")
            if otherHum and otherHum ~= hum then
                return true
            end
        end
    end
    return false
end
_G.RJR_SeatTakenByOther = SeatTakenByOther
local SEAT_DRIFT = 60
local BODY_STILL = 30
_G.RJR_SeatConfirmed = function(seat)
    local _, hrp, hum = GetCharacterParts()
    if not hum or not seat or not seat.Parent then
        return false
    end
    if hum.SeatPart ~= seat then
        return false
    end
    if SeatTakenByOther(seat, hum) then
        return false
    end
    if not hrp then
        return true
    end
    local st = SeatPhantomState.since[seat]
    if not st then
        SeatPhantomState.since[seat] = { seatPos = seat.Position, bodyPos = hrp.Position, at = os.clock() }
        return true
    end
    local seatMoved = (seat.Position - st.seatPos).Magnitude
    local bodyMoved = (hrp.Position - st.bodyPos).Magnitude
    if seatMoved > SEAT_DRIFT and bodyMoved < BODY_STILL then
        if os.clock() - st.at >= SeatPhantomState.grace then
            return false
        end
    elseif os.clock() - st.at >= SeatPhantomState.grace then
        st.seatPos, st.bodyPos, st.at = seat.Position, hrp.Position, os.clock()
    end
    return true
end
_G.RJR_BreakPhantomSeat = function(seat)
    local _, hrp, hum = GetCharacterParts()
    if not hum then
        return false
    end
    local Target = seat or hum.SeatPart
    StandUpFromSeat(Target, hum, hrp)
    ClearHover()
    if Target then
        SeatPhantomState.since[Target] = nil
    end
    task.wait(0.15)
    local _, _, hum2 = GetCharacterParts()
    return hum2 == nil or not SeatAttached(hum2)
end
end
local function CheckItem(Item, Mode)
    if not Character or not HRP or not HD then
        return nil
    end
    if Mode == "Find" then
        for _, v in ipairs(Character:GetChildren()) do
            if string.find(v.Name, Item, 1, true) then
                return v
            end
        end
        for _, v in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if string.find(v.Name, Item, 1, true) then
                return v
            end
        end
    else
        return Character:FindFirstChild(Item) or LocalPlayer.Backpack:FindFirstChild(Item)
    end
end
function CheckSkill(Weapon, Key)
    local ok, result = pcall(function()
        local Item = CheckItem(Weapon)
        if not Item then
            return false
        end
        local Weapon2 = Item.ToolTip
        local Skills = nil
        if Weapon2 == "Melee" then
            Skills = _G.SkillMelee
        elseif Weapon2 == "Sword" then
            Skills = _G.SkillSword
        elseif Weapon2 == "Blox Fruit" then
            Skills = _G.SkillFruit
        elseif Weapon2 == "Gun" then
            Skills = _G.SkillGun
        end
        if not Skills then
            return false
        end
        for _, v in ipairs(Skills) do
            if v == Key then
                return true
            end
        end
        return false
    end)
    return ok and result
end
local function Equip_Auto(Tool)
    if not Character or not HRP or not HD then
        return
    end
    if HD.Health > 0 and LocalPlayer:FindFirstChild("Backpack") then
        if Tool == "Melee" or Tool == "Sword" or Tool == "Gun" or Tool == "Blox Fruit" then
            for i, v in pairs(LocalPlayer.Backpack:GetChildren()) do
                if v.ToolTip == Tool then
                    HD:EquipTool(v)
                    break
                end
            end
        else
            for i, v in pairs(LocalPlayer.Backpack:GetChildren()) do
                if v.Name == Tool then
                    HD:EquipTool(v)
                    break
                end
            end
        end
    end
end
function HasDragonstormEquipped()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tool = hum and hum:FindFirstChildOfClass("Tool")
    return tool ~= nil and tool.Name == "Dragonstorm"
end
local RJR_AimBegin, RJR_AimEndSoon
CombatAPI.SkillKeyHold = 0.1
CombatAPI.DirectKeys = { Z = true, X = true, C = true, V = true, F = true }
function CombatAPI.GameGlobal()
    if CombatAPI.GlobalMod then
        return CombatAPI.GlobalMod
    end
    local mod = RS:FindFirstChild("Global")
    if not mod then
        return nil
    end
    local ok, g = pcall(require, mod)
    if ok and type(g) == "table" then
        CombatAPI.GlobalMod = g
        return g
    end
    return nil
end
function CombatAPI.CastDirect(key, hold)
    local name = typeof(key) == "EnumItem" and key.Name or (type(key) == "string" and key:upper())
    if not name or not CombatAPI.DirectKeys[name] then
        return false
    end
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool or type(debug) ~= "table" or type(debug.getupvalue) ~= "function" then
        return false
    end
    local g = CombatAPI.GameGlobal()
    local casFunc = g and g.casFunc
    if type(casFunc) ~= "function" then
        return false
    end
    local checked, owner = pcall(debug.getupvalue, casFunc, 1)
    if not checked or owner ~= tool then
        return false
    end
    local code = Enum.KeyCode[name]
    local changed = Instance.new("BindableEvent")
    local input = {
        KeyCode = code,
        UserInputState = Enum.UserInputState.Begin,
        Changed = changed.Event,
        Position = Vector2.zero,
    }
    local failed = false
    task.spawn(function()
        if not pcall(casFunc, "DevilFruit", Enum.UserInputState.Begin, input, code) then
            failed = true
        end
        changed:Destroy()
    end)
    task.wait(tonumber(hold) or CombatAPI.SkillKeyHold)
    input.UserInputState = Enum.UserInputState.End
    changed:Fire("UserInputState")
    return not failed
end
function CombatAPI.SendKey(key, hold)
    local valid, code = pcall(function()
        return typeof(key) == "EnumItem" and key or Enum.KeyCode[tostring(key):upper()]
    end)
    if not valid or not code then
        return false
    end
    pcall(function()
        local focused = game:GetService("UserInputService"):GetFocusedTextBox()
        if focused then
            focused:ReleaseFocus(false)
        end
    end)
    local ok = pcall(function()
        VirtualInputManager:SendKeyEvent(true, code, false, game)
        task.wait(tonumber(hold) or CombatAPI.SkillKeyHold)
    end)
    pcall(function()
        VirtualInputManager:SendKeyEvent(false, code, false, game)
    end)
    return ok
end
function CombatAPI.StillCasting()
    local g = CombatAPI.GameGlobal()
    return g ~= nil and g.busy and true or false
end
function CombatAPI.Cast(key, target, hold)
    if RJR_AimBegin then
        RJR_AimBegin(target or AttackModel)
    end
    if not CombatAPI.CastDirect(key, hold or CombatAPI.SkillKeyHold) then
        CombatAPI.SendKey(key, hold or CombatAPI.SkillKeyHold)
    end
    if RJR_AimEndSoon then
        RJR_AimEndSoon(0.6, true)
    end
end
function Skill_Auto(Key)
    CombatAPI.Cast(Key, AttackModel)
end
do
    local SkillOrder = {"Melee", "Sword", "Blox Fruit", "Gun"}
    local SkillVars = {Melee="SkillMelee", Sword="SkillSword", ["Blox Fruit"]="SkillFruit", Gun="SkillGun"}
    local lastFruitAt = 0
    local SkillNodeCache = setmetatable({}, { __mode = "k" })
    local SkillCastAt = {}
    local LastSkillScan, LastAllWeapon = 0, 0
    local function ToolOf(tip)
        local function scan(container)
            if not container then return nil end
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and tool.ToolTip == tip then return tool end
            end
        end
        return scan(LocalPlayer.Character) or scan(LocalPlayer:FindFirstChild("Backpack"))
    end
    local function Allowed(tip, key)
        local list = _G[SkillVars[tip] or ""]
        if type(list) ~= "table" then return false end
        local hasMap = false
        for name, flag in pairs(list) do
            if type(name) == "string" and type(flag) == "boolean" then hasMap = true; break end
        end
        if hasMap then return list[key] == true end
        return table.find(list, key) ~= nil
    end
    local function HasSkills(tip)
        for _, key in ipairs({"Z", "X", "C", "V", "F"}) do
            if Allowed(tip, key) then return true end
        end
        return false
    end
    local function CoolReady(cooldown)
        local ok, scale = pcall(function()
            return cooldown.Size.X.Scale
        end)
        if not ok or scale == nil then
            return false
        end
        if scale == 0 then
            return true
        end
        if scale <= 0.4 then
            local data = LocalPlayer:FindFirstChild("Data")
            local race = data and data:FindFirstChild("Race")
            if race and race.Value == "Ghoul" then
                local ok2, left = pcall(function()
                    local hud = LocalPlayer.PlayerGui.Main.BottomHUDList.UniversalContextButtons
                    return tonumber(hud.BoundActionRaceAbility.CooldownLabel.Text)
                end)
                if ok2 and left and left >= 22 then
                    return true
                end
            end
        end
        return false
    end
    local function SkillNodes(btn)
        local nodes = SkillNodeCache[btn]
        if nodes and nodes.cooldown and nodes.cooldown.Parent then
            return nodes
        end
        local cd = btn:FindFirstChild("Cooldown", true)
        local lv = btn:FindFirstChild("Level")
        nodes = (cd and lv) and { cooldown = cd, level = lv } or nil
        SkillNodeCache[btn] = nodes
        return nodes
    end
    local function ReadySkill(container, char, backpack, now)
        local item = char:FindFirstChild(container.Name)
            or (backpack and backpack:FindFirstChild(container.Name))
        if not item or not item:IsA("Tool") then
            return nil
        end
        local tip = item.ToolTip
        if not HasSkills(tip) then
            return nil
        end
        for _, btn in ipairs(container:GetChildren()) do
            if btn:IsA("GuiObject") and Allowed(tip, btn.Name) then
                local lastCast = SkillCastAt[container.Name .. btn.Name] or 0
                if now - lastCast >= 0.15 then
                    local nodes = SkillNodes(btn)
                    if nodes and CoolReady(nodes.cooldown) then
                        local lvlOk = true
                        local levelText = nodes.level.Text
                        if levelText ~= "" then
                            local num = tonumber(levelText:match("%d+"))
                            local itemLevel = item:FindFirstChild("Level")
                            lvlOk = num ~= nil and itemLevel ~= nil and num <= itemLevel.Value
                        end
                        if lvlOk then
                            return btn.Name
                        end
                    end
                end
            end
        end
        return nil
    end
    local function WaitEquipped(tool, timeout)
        local deadline = os.clock() + (timeout or 0.4)
        local stableSince = nil
        repeat
            local char = LocalPlayer.Character
            local equipped = char and char:FindFirstChildOfClass("Tool")
            if equipped == tool then
                stableSince = stableSince or os.clock()
                if os.clock() - stableSince >= 0.1 then
                    return true
                end
            else
                stableSince = nil
            end
            task.wait()
        until os.clock() >= deadline
        local char = LocalPlayer.Character
        return char ~= nil and char:FindFirstChildOfClass("Tool") == tool
    end
    local function CastOn(containerName, key, target)
        if target and target.Name == "Terrorshark" then
            return
        end
        local char = LocalPlayer.Character
        if not char then
            return
        end
        local tool = char:FindFirstChild(containerName)
        if not tool then
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            tool = backpack and backpack:FindFirstChild(containerName)
            local hum = char:FindFirstChildOfClass("Humanoid")
            if tool and hum and not SeatAttached(hum) then
                pcall(function()
                    hum:EquipTool(tool)
                end)
            end
        end
        if not tool or not WaitEquipped(tool, 0.4) then
            return
        end
        if not _G.AutoLeviathanFull or NavigationOwner or AttackModel ~= target or not target.Parent then
            return
        end
        CombatAPI.Cast(key, target)
    end
    CombatAPI.TargetPart = function(model, root)
        if not model or not model.Parent then return nil end
        for _, name in ipairs({"Hitbox11", "Leviathan Segment", "Hitbox", "Engine"}) do
            local part = model:FindFirstChild(name)
            if part and part:IsA("BasePart") then return part end
        end
        return root or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("RootPart")
            or model.PrimaryPart or model:FindFirstChild("Head")
    end
    CombatAPI.Skills = function()
        if SkillCoolDown then return end
        if NavigationOwner then return end
        if not _G.AutoLeviathanFull then return end
        local target = AttackModel
        if not target or not target.Parent or target.Name == "Terrorshark" then return end
        local now = os.clock()
        if now - LastSkillScan < 0.06 then return end
        LastSkillScan = now
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local mainGui = pg and pg:FindFirstChild("Main")
        local skills = mainGui and mainGui:FindFirstChild("Skills")
        if not skills then return end
        local char, _, hum = GetCharacterParts()
        if not char or not hum then return end
        if SeatAttached(hum) then return end
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local equipped = char:FindFirstChildOfClass("Tool")
        local pickName, pickKey = nil, nil
        for _, container in ipairs(skills:GetChildren()) do
            local key = ReadySkill(container, char, backpack, now)
            if key then
                if equipped and container.Name == equipped.Name then
                    pickName, pickKey = container.Name, key
                    break
                elseif not pickName then
                    pickName, pickKey = container.Name, key
                end
            end
        end
        if not pickName then
            if now - LastAllWeapon >= 10 then
                LastAllWeapon = now
                for _, tip in ipairs(SkillOrder) do
                    if HasSkills(tip) then
                        local tool = ToolOf(tip)
                        if tool and tool.Parent ~= char then
                            pcall(function()
                                hum:EquipTool(tool)
                            end)
                            task.wait()
                        end
                    end
                end
            end
            return
        end
        SkillCastAt[pickName .. pickKey] = now
        SkillCoolDown = true
        task.spawn(function()
            local ok, err = pcall(CastOn, pickName, pickKey, target)
            SkillCoolDown = false
            if not ok then
                warn("[Leviathan] skill cast: " .. tostring(err))
            end
        end)
    end
    CombatAPI.FruitM1 = function()
        if not _G.FruitM1 or not _G.AutoLeviathanFull or NavigationOwner or SkillCoolDown then return end
        local now = os.clock()
        if now - lastFruitAt < 0.05 then return end
        local model = AttackModel
        local char, root, hum = GetCharacterParts()
        if not model or not model.Parent or not root or not hum or hum.Health <= 0 or SeatAttached(hum, root) then return end
        local target = CombatAPI.TargetPart(model)
        if not target or not target.Parent then return end
        local delta = target.Position - root.Position
        if delta.Magnitude < 0.001 or delta.Magnitude > 450 then return end
        local tool = ToolOf("Blox Fruit")
        if not tool then return end
        lastFruitAt = now
        local remote = tool:FindFirstChild("LeftClickRemote")
        if not remote then
            local event = tool:FindFirstChild("RemoteEvent")
            if event and event:IsA("RemoteEvent") then event:FireServer(target.Position); return end
            local fn = tool:FindFirstChild("RemoteFunction")
            if fn and fn:IsA("RemoteFunction") then fn:InvokeServer("TAP") end
            return
        end
        if tool.Name == "Mammoth-Mammoth" then remote:FireServer(target.Position); return end
        local dir = delta.Unit
        remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true)
    end
end
local function CoolDown_Auto()
    return CombatAPI.Skills()
end
local function Haki_Auto()
    if not _G.AutoBuso then
        return
    end
    if Character and HRP then
        if not Character:FindFirstChild("HasBuso") then
            pcall(function()
                CommF:InvokeServer("Buso")
            end)
        end
    end
end
local function CheckSkillTable(value, fromDropdown)
    local out, seen = {}, {}
    local function add(name)
        if type(name) == "string" and name ~= "" and not seen[name] then
            seen[name] = true
            out[#out + 1] = name
        end
    end
    if type(value) == "table" then
        local useMap = fromDropdown == true
        for key, flag in pairs(value) do
            if type(key) == "string" and type(flag) == "boolean" then useMap = true; break end
        end
        if useMap then
            for key, flag in pairs(value) do
                if type(key) == "string" and flag == true then add(key) end
            end
        else
            for _, name in ipairs(value) do add(name) end
        end
    elseif type(value) == "string" then
        add(value)
    end
    return out
end
function Attack_Clone(inst)
    if typeof(cloneref) == "function" then
        return cloneref(inst)
    end
    return inst
end
local function Attack_CaptureRemote(R)
    if R and R:IsA("RemoteEvent") and R:GetAttribute("Id") then
        AttackObfuscatedRemote = R
        AttackObfuscatedId = R:GetAttribute("Id")
    end
end
do
    local folders = {"Util", "Common", "Remotes", "Assets", "FX"}
    for _, name in ipairs(folders) do
        local folder = RS:FindFirstChild(name)
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                Attack_CaptureRemote(child)
            end
            folder.ChildAdded:Connect(function(child)
                Attack_CaptureRemote(child)
            end)
        end
    end
end
function Attack_EnsureRemotes()
    if not AttackNet then
        local modules = RS:FindFirstChild("Modules")
        AttackNet = modules and modules:FindFirstChild("Net")
    end
    if not AttackNet then
        return false
    end
    if not AttackRegisterAttack then
        AttackRegisterAttack = AttackNet:FindFirstChild("RE/RegisterAttack") or AttackNet:FindFirstChild("RegisterAttack")
    end
    if not AttackRegisterHit then
        AttackRegisterHit = AttackNet:FindFirstChild("RE/RegisterHit") or AttackNet:FindFirstChild("RegisterHit")
    end
    if not AttackSeedRemote then
        AttackSeedRemote = AttackNet:FindFirstChild("seed")
    end
    return AttackRegisterAttack ~= nil and AttackRegisterHit ~= nil
end
local AttackHitCache, AttackHitOrigin, AttackHitAt
function Attack_BuildHitList(character, origin)
    local now = os.clock()
    if AttackHitCache and AttackHitOrigin
        and (now - AttackHitAt) < 0.1
        and (origin - AttackHitOrigin).Magnitude < 40 then
        return AttackHitCache
    end
    local hitList = AttackHitCache or {}
    table.clear(hitList)
    local folders = {workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Characters")}
    for _, folder in ipairs(folders) do
        if folder then
            for _, model in ipairs(folder:GetChildren()) do
                if model ~= character then
                    local root = model:FindFirstChild("HumanoidRootPart")
                    local hum = model:FindFirstChild("Humanoid")
                    if root and hum and hum.Health > 0 and (root.Position - origin).Magnitude <= 60 then
                        for _, part in ipairs(model:GetChildren()) do
                            if part:IsA("BasePart") then
                                hitList[#hitList + 1] = {model, part}
                            end
                        end
                    end
                end
            end
        end
    end
    AttackHitCache, AttackHitOrigin, AttackHitAt = hitList, origin, now
    return hitList
end
function Attack_GetSeed()
    local now = os.clock()
    if AttackSeedCache and (now - AttackSeedAt) < 1 then
        return AttackSeedCache
    end
    if AttackSeedRemote then
        local ok, seed = pcall(function()
            return AttackSeedRemote:InvokeServer()
        end)
        if ok and seed then
            AttackSeedCache = seed
            AttackSeedAt = now
            return seed
        end
    end
    return AttackSeedCache or 1
end
function Attack_Auto()
    if not Character or not HRP or not HD then
        return
    end
    local tool = Character:FindFirstChildOfClass("Tool")
    if not tool then
        return
    end
    local WT = tool:GetAttribute("WeaponType")
    if WT ~= "Melee" and WT ~= "Sword" then
        return
    end
    if not Attack_EnsureRemotes() then
        return
    end
    local hitList = Attack_BuildHitList(Character, HRP.Position)
    if #hitList == 0 then
        return
    end
    pcall(function()
        local okNet, netApi = pcall(function()
            return require(AttackNet)
        end)
        if okNet and netApi and netApi.RemoteEvent then
            pcall(netApi.RemoteEvent, netApi, "RegisterHit", true)
        end
        AttackRegisterAttack:FireServer()
        local primaryModel = hitList[1][1]
        local head = primaryModel and primaryModel:FindFirstChild("Head")
        if not head then
            return
        end
        if _G.FastAttack_Mode == "1" then
            AttackRegisterHit:FireServer(head, hitList)
        else
            AttackRegisterHit:FireServer(head, hitList, {}, tostring(LocalPlayer.UserId):sub(2, 4) ..
                tostring(coroutine.running()):sub(11, 15))
        end
        if AttackObfuscatedRemote and AttackObfuscatedId then
            local key = math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1
            local encName = string.gsub("RE/RegisterHit", ".", function(c)
                return string.char(bit32.bxor(string.byte(c), key))
            end)
            local encId = bit32.bxor(AttackObfuscatedId + 909090, Attack_GetSeed() * 2)
            Attack_Clone(AttackObfuscatedRemote):FireServer(encName, encId, head, hitList)
        end
    end)
end
local function TargetPos(inst)
    if not inst then
        return nil
    end
    if inst:IsA("BasePart") then
        return inst.Position
    end
    if inst:IsA("Model") then
        local primary = inst.PrimaryPart
        if primary then
            return primary.Position
        end
        local part = inst:FindFirstChildWhichIsA("BasePart")
        if part then
            return part.Position
        end
    end
    local ok, center = pcall(function()
        return inst:GetBoundingBox()
    end)
    if ok and center then
        return center.Position
    end
    return nil
end
local HeartPosCache = { inst = nil, part = nil }
local function GetHeartPos(Heart)
    if not Heart then
        return nil
    end
    if HeartPosCache.inst ~= Heart then
        HeartPosCache.inst = Heart
        HeartPosCache.part = nil
    end
    local part = HeartPosCache.part
    if not part or not part.Parent then
        if Heart:IsA("BasePart") then
            part = Heart
        elseif Heart:IsA("Model") then
            part = Heart.PrimaryPart
                or Heart:FindFirstChildWhichIsA("BasePart")
                or Heart:FindFirstChildWhichIsA("BasePart", true)
        end
        HeartPosCache.part = part
    end
    if part and part.Parent then
        return part.Position
    end
    return nil
end
local function IsFrozenHeartHarpooned()
    local mapFolder = game:GetService("Workspace"):FindFirstChild("Map")
    if mapFolder then
        local frozenHeart = mapFolder:FindFirstChild("FrozenHeart")
        if frozenHeart then
            local inside = frozenHeart:FindFirstChild("Inside")
            if inside then
                return inside:GetAttribute("Harpooned") or false
            end
        end
    end
    return false
end
function HarpoonBallWelded()
    local roots = { workspace }
    local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
    if worldOrigin then
        roots[#roots + 1] = worldOrigin
    end
    for _, root in ipairs(roots) do
        local ball = root:FindFirstChild("CannonBall", true)
        if ball and ball:IsA("BasePart") and ball:FindFirstChild("Harpoon") then
            if ball:GetAttribute("Welded") then
                return true
            end
        end
    end
    return false
end
local function HeartHookDetected(BaselineY)
    if IsFrozenHeartHarpooned() then
        return true
    end
    local mapFolder = workspace:FindFirstChild("Map")
    local heart = mapFolder and mapFolder:FindFirstChild("FrozenHeart")
    if not heart then
        return false
    end
    local pos = GetHeartPos(heart)
    if pos and BaselineY and BaselineY > 110 then
        if pos.Y <= 110 then
            return true
        end
        if (BaselineY - pos.Y) >= 60 then
            return true
        end
    end
    return HarpoonBallWelded()
end
local function Leviathan_CommF()
    local CommF2 = CommF
    if not CommF2 then
        local remotes = RS:FindFirstChild("Remotes")
        CommF2 = remotes and remotes:FindFirstChild("CommF_")
    end
    return CommF2
end
local BribeCache = nil
local BribeCacheAt = 0
local function GetBribeStatus()
    if BribeCache and os.clock() - BribeCacheAt < 2 then
        return BribeCache
    end
    local CommF2 = Leviathan_CommF()
    if not CommF2 then
        return nil
    end
    local ok, result = pcall(function()
        return CommF2:InvokeServer("InfoLeviathan", "1")
    end)
    if ok then
        local n = tonumber(result)
        if n then
            BribeCache = n
            BribeCacheAt = os.clock()
            return n
        end
        BribeCache = 5
        BribeCacheAt = os.clock()
        return 5
    end
    return nil
end
function DoBribe()
    local CommF2 = Leviathan_CommF()
    if not CommF2 then
        return nil
    end
    local ok, result = pcall(function()
        return CommF2:InvokeServer("InfoLeviathan", "2")
    end)
    if ok then
        return result
    end
    return nil
end
function BribeUntilDone()
    local S0 = GetBribeStatus()
    if S0 == 5 or S0 == -1 or S0 == nil then
        return
    end
    for i = 1, 4 do
        SetStatus("Sobornando al espía (intento " .. i .. "/4)")
        DoBribe()
        task.wait(0.5)
        local S = GetBribeStatus()
        if S == 5 or S == -1 or S == nil then
            break
        end
    end
end
local BoatDealerCF = CFrame.new(-16917.1523, 8.59936905, 511.799042)
local BoatFindRange = 5000
local CruiseWP_A = CFrame.new(-44541.7617, 30.0003204, -1244.8584)
local CruiseWP_B = CFrame.new(-90000, 30.0003204, -1244.8584)
CruiseWP_Far = CFrame.new(-9000000000, 30.0003204, -1244.8584)
SailArriveDist = 40
local function IsBeastHunterBoat(boat)
    if not boat then
        return false
    end
    if _G.SoloSeaFarm then return boat.Name == _G.SoloSeaBoat end
    return boat.Name == "Beast Hunter"
end
local function BoatOwnerMatch(boat, player)
    local Owner = boat and boat:FindFirstChild("Owner")
    if not Owner or not player then
        return false
    end
    if Owner.Value == player then
        return true
    end
    if typeof(Owner.Value) == "string" and Owner.Value == player.Name then
        return true
    end
    if tostring(Owner.Value) == player.Name then
        return true
    end
    return false
end
function BoatOf(seat)
    local node = seat
    while node do
        if node.Parent and node.Parent.Name == "Boats" then
            return node
        end
        node = node.Parent
    end
    return nil
end
local function AbandonIfTooFar(seat)
    if not seat or not seat.Parent then
        return false
    end
    local boat = BoatOf(seat)
    if not boat or not IsBeastHunterBoat(boat) then
        return false
    end
    if not BoatOwnerMatch(boat, LocalPlayer) then
        return false
    end
    local _, hrp = GetCharacterParts()
    if not hrp then
        return false
    end
    if (hrp.Position - seat.Position).Magnitude > BoatFindRange then
        _G.RJR_AbandonedBoats[boat] = true
        SetStatus("Barco a más de " .. BoatFindRange .. ", lo abandono y compro otro")
        print("[Leviathan] Barco fuera de rango, abandonado: " .. boat.Name)
        return true
    end
    return false
end
local function IsBoatDead(boat)
    if not boat then
        return false
    end
    local Humanoid = boat:FindFirstChild("Humanoid")
    if Humanoid then
        if Humanoid:IsA("ValueBase") then
            local ok, v = pcall(function()
                return Humanoid.Value
            end)
            if ok and v ~= nil then
                return v <= 0
            end
        elseif Humanoid:IsA("Humanoid") then
            return Humanoid.Health <= 0
        end
    end
    local Health = boat:FindFirstChild("Health")
    if Health and Health:IsA("ValueBase") then
        local ok2, v2 = pcall(function()
            return Health.Value
        end)
        if ok2 and v2 ~= nil then
            return v2 <= 0
        end
    end
    local HRPValue = boat:FindFirstChild("HumanoidRootPart")
    if HRPValue and HRPValue:IsA("ValueBase") then
        local ok3, v3 = pcall(function()
            return HRPValue.Value
        end)
        if ok3 and v3 ~= nil then
            return v3 <= 0
        end
    end
    return false
end
_G.RJR_AbandonedBoats = _G.RJR_AbandonedBoats or setmetatable({}, { __mode = "k" })
local function OwnedBoatsOf(player)
    local result = {}
    local boats = workspace:FindFirstChild("Boats")
    if not boats or not player then
        return result
    end
    for _, boat in ipairs(boats:GetChildren()) do
        if IsBeastHunterBoat(boat) and BoatOwnerMatch(boat, player)
        and not _G.RJR_AbandonedBoats[boat] then
            table.insert(result, boat)
        end
    end
    return result
end
local function OwnBoatUnusable(player, isCrew)
    if _G.RJR_Resetting then
        return true
    end
    local boats = OwnedBoatsOf(player)
    if #boats == 0 then
        return false
    end
    local _, hrp = GetCharacterParts()
    if not hrp and not isCrew then
        return false
    end
    for _, boat in ipairs(boats) do
        if not IsBoatDead(boat) then
            if isCrew then
                return false
            end
            local seat = boat:FindFirstChild("VehicleSeat") or boat:FindFirstChildWhichIsA("BasePart", true)
            if hrp and seat and (seat.Position - hrp.Position).Magnitude <= BoatFindRange then
                return false
            end
        end
    end
    return true
end
local function GetOwnBoat(includeDead)
    local boats = workspace:FindFirstChild("Boats")
    if not boats then
        return nil
    end
    local _, hrp = GetCharacterParts()
    local myPos = hrp and hrp.Position
    if not myPos then
        return nil
    end
    for _, boat in ipairs(boats:GetChildren()) do
        local owner = boat:FindFirstChild("Owner")
        if owner and (owner.Value == LocalPlayer or tostring(owner.Value) == LocalPlayer.Name)
            and (not _G.SoloSeaFarm or boat.Name == _G.SoloSeaBoat) then
            if (includeDead or not IsBoatDead(boat)) and not _G.RJR_AbandonedBoats[boat] then
                local seat = boat:FindFirstChild("VehicleSeat") or boat.PrimaryPart
                    or boat:FindFirstChildWhichIsA("BasePart", true)
                if seat and (seat.Position - myPos).Magnitude <= BoatFindRange then
                    return boat
                end
                _G.RJR_AbandonedBoats[boat] = true
                print("[Leviathan] Barco fuera de rango, abandonado: " .. boat.Name)
            end
        end
    end
    return nil
end
local function GetCaptainBoat()
    local boats = workspace:FindFirstChild("Boats")
    if not boats then
        return nil
    end
    local captain = Players:FindFirstChild(_G.FollowTarget)
    if not captain then
        return nil
    end
    local _, hrp = GetCharacterParts()
    local myPos = hrp and hrp.Position
    if not myPos then
        return nil
    end
    for _, boat in ipairs(boats:GetChildren()) do
        local owner = boat:FindFirstChild("Owner")
        if owner and (owner.Value == captain or tostring(owner.Value) == captain.Name)
        and not _G.RJR_AbandonedBoats[boat] then
            if not IsBoatDead(boat) then
                local seat = boat:FindFirstChild("VehicleSeat") or boat.PrimaryPart
                    or boat:FindFirstChildWhichIsA("BasePart", true)
                if seat and (seat.Position - myPos).Magnitude <= BoatFindRange then
                    return boat
                end
            end
        end
    end
    return nil
end
local function GetCaptainHRP()
    local captain = Players:FindFirstChild(_G.FollowTarget)
    local char = captain and captain.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end
local function KeepFacing()
    local _, hrpNow = GetCharacterParts()
    if hrpNow then
        return hrpNow.CFrame - hrpNow.CFrame.Position
    end
    return CFrame.new()
end
function LiveSeatCF(seat)
    return function()
        if not seat or not seat.Parent then
            return nil
        end
        return seat.CFrame
    end
end
local function LiveCaptainTopCF(height)
    return function()
        local capHrp = GetCaptainHRP()
        if not capHrp then
            return nil
        end
        return CFrame.new(capHrp.Position + Vector3.new(0, height or 35, 0)) * KeepFacing()
    end
end
local function LiveHeartCF(height)
    return function()
        local Map = workspace:FindFirstChild("Map")
        local Heart = Map and Map:FindFirstChild("FrozenHeart")
        local hp = Heart and GetHeartPos(Heart)
        if not hp then
            return nil
        end
        return (CFrame.new(hp) * CFrame.new(0, height or 35, 0)) * KeepFacing()
    end
end
local function LiveGateCF(height)
    return function()
        local Map = workspace:FindFirstChild("Map")
        local Gate = Map and Map:FindFirstChild("LeviathanGate")
        local Watcher = Gate and Gate:FindFirstChild("FrozenWatcherPart")
        local wp = Watcher and TargetPos(Watcher)
        if not wp then
            return nil
        end
        return (CFrame.new(wp) * CFrame.new(0, height or 5, 0)) * KeepFacing()
    end
end
local function LiveSelfCF(minY)
    return function()
        local _, hrp = GetCharacterParts()
        if not hrp then
            return nil
        end
        return CFrame.new(hrp.Position.X, math.max(hrp.Position.Y, minY or 50), hrp.Position.Z) * KeepFacing()
    end
end
function LiveFixedCF(cf)
    return function()
        return cf
    end
end
do
    local KenStatusKey, KenDetail = "ken.status.off", ""
    _G.RJR_KenStatus = function()
        return KenStatusKey, KenDetail
    end
    local function KenChar()
        local char = LocalPlayer.Character
        if not char or not char.Parent then
            return nil
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            return nil
        end
        return char
    end
    local function KenUnlocked(char)
        local okTag, tagged = pcall(function()
            return game:GetService("CollectionService"):HasTag(char, "Ken")
        end)
        return (okTag and tagged) and true or false
    end
    local function KenOn()
        local blur = game:GetService("Lighting"):FindFirstChild("Blur")
        return (blur and blur.Enabled) and true or false
    end
    local function KenDodgesText()
        local ok, text = pcall(function()
            local gui = LocalPlayer:FindFirstChild("PlayerGui")
            local main = gui and gui:FindFirstChild("Main")
            local list = main and main:FindFirstChild("BottomHUDList")
            local buttons = list and list:FindFirstChild("UniversalContextButtons")
            local button = buttons and buttons:FindFirstChild("BoundActionKen")
            local label = button and button:FindFirstChild("DodgesLeftLabel")
            local value = label and label.Text
            if type(value) == "string" and value ~= "" then
                return " (" .. value .. ")"
            end
            return ""
        end)
        return (ok and text) or ""
    end
    local function KenPressKey()
        local remotes = RS:FindFirstChild("Remotes")
        local commE = remotes and remotes:FindFirstChild("CommE")
        if commE and commE:IsA("RemoteEvent") then
            pcall(function() commE:FireServer("Ken", true) end)
        end
    end
    local KenNextAt, KenFailCount = 0, 0
    _G.RJR_KenLoopGen = 0
    _G.RJR_StartKenLoop = function()
        _G.RJR_KenLoopGen = _G.RJR_KenLoopGen + 1
        local myGen = _G.RJR_KenLoopGen
        task.spawn(function()
            while _G.RJR_KenLoopGen == myGen do
                task.wait(0.5)
                if not _G.AutoKen then
                    KenNextAt, KenFailCount = 0, 0
                    KenStatusKey, KenDetail = "ken.status.off", ""
                else
                    local char = KenChar()
                    if not char then
                        KenNextAt, KenFailCount = 0, 0
                    elseif not KenUnlocked(char) then
                        KenStatusKey, KenDetail = "ken.status.locked", ""
                    elseif KenOn() then
                        KenNextAt, KenFailCount = 0, 0
                        KenDetail = KenDodgesText()
                        KenStatusKey = "ken.status.on"
                    elseif os.clock() >= KenNextAt then
                        if KenFailCount >= 2 then
                            KenStatusKey, KenDetail = "ken.status.fail", ""
                            KenFailCount = 0
                            KenNextAt = os.clock() + 30
                        else
                            KenStatusKey, KenDetail = "ken.status.trying", ""
                            KenPressKey()
                            KenFailCount = KenFailCount + 1
                            KenNextAt = os.clock() + 2.5
                        end
                    end
                end
            end
        end)
    end
    _G.RJR_StartKenLoop()
end
local function GetCannons(boat)
    local cannons = {}
    if boat then
        for _, child in ipairs(boat:GetChildren()) do
            if child.Name == "Cannon" then
                table.insert(cannons, child)
            end
        end
    end
    return cannons
end
local function IsSeatOccupied(seat)
    if not seat then
        return false
    end
    local Weld = seat:FindFirstChild("SeatWeld")
    if Weld then
        local p1 = Weld.Part1
        if p1 and p1:IsA("BasePart") and p1:IsDescendantOf(workspace) then
            local ownerChar = p1:FindFirstAncestorWhichIsA("Model")
            local hum = ownerChar and ownerChar:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                return true
            end
        end
        pcall(function()
            Weld:Destroy()
        end)
    end
    for _, p in ipairs(Players:GetPlayers()) do
        local char = p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.SeatPart == seat and hum.Sit then
            return true
        end
    end
    return false
end
local function SeatHeldByOtherPlayer(seat, hum)
    if not seat or not seat.Parent then
        return false
    end
    local function IsOtherPlayerHumanoid(otherHum)
        if not otherHum or otherHum == hum or otherHum.Health <= 0 then
            return false
        end
        local model = otherHum.Parent
        local owner = model and Players:GetPlayerFromCharacter(model)
        return owner ~= nil and owner ~= LocalPlayer
    end
    local Occupant = seat.Occupant
    if Occupant and Occupant:IsA("Humanoid") and IsOtherPlayerHumanoid(Occupant) then
        return true
    end
    local Weld = seat:FindFirstChild("SeatWeld")
    if Weld then
        local p1 = Weld.Part1
        if p1 and p1:IsA("BasePart") and p1:IsDescendantOf(workspace) then
            local model = p1:FindFirstAncestorWhichIsA("Model")
            if IsOtherPlayerHumanoid(model and model:FindFirstChildOfClass("Humanoid")) then
                return true
            end
        end
    end
    return false
end
local function CountTeammatesOnBoat(boat)
    if not boat or not boat.Parent then
        return 0
    end
    local Count = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local seat = hum and hum.SeatPart
            if seat and seat.Parent and seat:IsDescendantOf(boat) and hum.Sit then
                Count = Count + 1
            end
        end
    end
    if Count == 0 then
        for _, cannon in ipairs(GetCannons(boat)) do
            local seat = cannon:FindFirstChild("Seat")
            if IsSeatOccupied(seat) then
                Count = Count + 1
            end
        end
    end
    return Count
end
function CountPlayersNear(pos, range)
    if not pos then
        return 0
    end
    local Count = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root and hum and hum.Health > 0 and (root.Position - pos).Magnitude <= range then
                Count = Count + 1
            end
        end
    end
    return Count
end
local function IsSittingOn(seat)
    local _, _, hum = GetCharacterParts()
    if not hum or not seat or not seat.Parent then
        return false
    end
    return hum.SeatPart == seat and SeatAttached(hum)
end
local function IsOnBoat()
    local _, _, hum = GetCharacterParts()
    return hum ~= nil and (hum.SeatPart ~= nil or hum.Sit)
end
local RestoreWallClip = nil
local function Unseat()
    if RestoreWallClip then
        pcall(RestoreWallClip)
    end
    ClearHover()
    AttackModel = nil
    AttackStandFn = nil
    FightTarget = nil
    do
        local _, hrp0, hum0 = GetCharacterParts()
        if hum0 and SeatAttached(hum0, hrp0) then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                task.wait()
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
            end)
            local JumpStart = os.clock()
            while os.clock() - JumpStart < 2 and hum0.SeatPart ~= nil do
                pcall(function()
                    hum0.Jump = true
                end)
                task.wait(0.1)
            end
            if hum0.SeatPart == nil then
                local _, hrpJ = GetCharacterParts()
                if hrpJ and _G.AutoLeviathanFull then
                    HoldCFrame = CFrame.new(hrpJ.Position.X, math.max(hrpJ.Position.Y + 5, WATER_HOLD_Y), hrpJ.Position.Z)
                        * (hrpJ.CFrame - hrpJ.CFrame.Position)
                end
                return true
            end
        end
    end
    for _ = 1, 3 do
        local _, hrp, hum = GetCharacterParts()
        if not hum or not SeatAttached(hum, hrp) then
            if hum and hum.Sit then
                pcall(function()
                    hum.Sit = false
                end)
            end
            return true
        end
        StandUpFromSeat(hum.SeatPart, hum, hrp)
        local UnseatStart = os.clock()
        while os.clock() - UnseatStart < 2 do
            local _, _, hum2 = GetCharacterParts()
            if hum2 and SeatAttached(hum2) then
                pcall(function()
                    hum2.Sit = false
                    hum2.PlatformStand = false
                    hum2.Jump = true
                    hum2:ChangeState(Enum.HumanoidStateType.GettingUp)
                end)
                task.wait(0.2)
            else
                return true
            end
        end
    end
    return false
end
local function BoardSeat(seat, timeout)
    timeout = timeout or 15
    if not seat or not seat.Parent then
        return false
    end
    if AbandonIfTooFar(seat) then
        return false
    end
    local start = os.clock()
    local Deadline = start + timeout
    while _G.AutoLeviathanFull and os.clock() < Deadline do
        if not seat or not seat.Parent then
            return false
        end
        if AbandonIfTooFar(seat) then
            return false
        end
        local _, hrp, hum = GetCharacterParts()
        if hum and hum.SeatPart == seat and SeatAttached(hum, hrp) then
            ClearHover()
            _G.RJR_BoardStall = nil
            return true
        end
        if SeatHeldByOtherPlayer(seat, hum) then
            ClearHover()
            _G.RJR_BoardStall = nil
            return false, true
        end
        if hum and SeatAttached(hum, hrp) then
            Unseat()
            task.wait(0.3)
        end
        if hrp then
            if (hrp.Position - seat.Position).Magnitude <= BoatFindRange then
                local Stall = _G.RJR_BoardStall
                local DSeat = (hrp.Position - seat.Position).Magnitude
                if DSeat > 15 and not TpActive and not Tweening then
                    if not Stall then
                        _G.RJR_BoardStall = { pos = hrp.Position, at = os.clock() }
                    elseif (hrp.Position - Stall.pos).Magnitude > 3 then
                        Stall.pos, Stall.at = hrp.Position, os.clock()
                    elseif os.clock() - Stall.at > 4 then
                        _G.RJR_BoardStall = nil
                        if _G.RJR_RecoverLock then
                            _G.RJR_RecoverLock("no avanzo al subir al asiento")
                        end
                        return false
                    end
                else
                    _G.RJR_BoardStall = nil
                end
                _tp(LiveSeatCF(seat), function()
                    if (not _G.AutoLeviathanFull) or (not seat or not seat.Parent) then
                        return true
                    end
                    local _, _, humNow = GetCharacterParts()
                    if humNow ~= nil and SeatAttached(humNow) then
                        return true
                    end
                    return SeatHeldByOtherPlayer(seat, humNow)
                end)
                local _, _, humAfter = GetCharacterParts()
                if SeatHeldByOtherPlayer(seat, humAfter) then
                    ClearHover()
                    _G.RJR_BoardStall = nil
                    return false, true
                end
            else
                AbandonIfTooFar(seat)
                return false
            end
        end
        task.wait(0.2)
    end
    return IsSittingOn(seat)
end
local function ForceUnseat(Seconds)
    local Deadline = os.clock() + (Seconds or 10)
    while _G.AutoLeviathanFull and os.clock() < Deadline do
        local _, _, hum = GetCharacterParts()
        if not hum or not SeatAttached(hum) then
            return true
        end
        Unseat()
        task.wait(0.3)
    end
    local _, _, hum = GetCharacterParts()
    return hum == nil or not SeatAttached(hum)
end
local function BoardSeatRetry(seat, timeout, attempts)
    attempts = attempts or 3
    for _ = 1, attempts do
        if not seat or not seat.Parent then
            return false
        end
        local Ok, Taken = BoardSeat(seat, timeout)
        if Ok then
            return true
        end
        if Taken then
            return false
        end
        Unseat()
        task.wait(0.5)
    end
    return false
end
local function DebugDumpBoats()
    local boats = workspace:FindFirstChild("Boats")
    print("=== [DEBUG] workspace.Boats al comprar ===")
    if not boats then
        print("[DEBUG] workspace.Boats no existe")
        return
    end
    local hrp = select(2, GetCharacterParts())
    for _, b in ipairs(boats:GetChildren()) do
        local Owner = b:FindFirstChild("Owner")
        local vs = b:FindFirstChild("VehicleSeat")
        local dist = (hrp and vs and (vs.Position - hrp.Position).Magnitude) or -1
        print(string.format("[DEBUG] barco=%s | claseOwner=%s | owner=%s | VehicleSeat=%s | dist=%.0f | esBeastHunter=%s",
            tostring(b.Name),
            Owner and Owner.ClassName or "nil",
            Owner and tostring(Owner.Value) or "-",
            tostring(vs ~= nil),
            dist,
            tostring(IsBeastHunterBoat(b))))
    end
end
local function BuyOwnBoat(Message)
    if NavigationOwner then
        SetStatus("Navegación ocupada: espero antes de comprar barco")
        return false
    end
    if _G.RJR_Resetting then
        SetStatus("Reinicio en curso: espero para comprar barco")
        return false
    end
    if OwnBoatUnusable(LocalPlayer, false) then
        SetStatus("Barco viejo inservible: espero el reinicio para recomprar")
        return false
    end
    SetStatus(Message or "El barco desapareció: vuelo a comprar otro")
    local _, _, humB = GetCharacterParts()
    if humB and (humB.Sit or humB.SeatPart ~= nil) then
        if not Unseat() then
            SetStatus("No pude bajarme antes de comprar: voy igual al vendedor")
        end
    end
    local start = os.clock()
    local Arrived = false
    while _G.AutoLeviathanFull and os.clock() - start < 90 do
        local _, hrp = GetCharacterParts()
        if hrp and (hrp.Position - BoatDealerCF.Position).Magnitude <= 20 then
            Arrived = true
            break
        end
        _tp(LiveFixedCF(BoatDealerCF), function()
            return (not _G.AutoLeviathanFull) or OwnBoatUnusable(LocalPlayer, false)
        end)
        task.wait(0.5)
    end
    if not Arrived then
        DebugDumpBoats()
        print("[DEBUG] BuyOwnBoat no llegó al vendedor de barcos", tostring(select(2, GetCharacterParts()) and select(2, GetCharacterParts()).Position or nil))
        SetStatus("No llegué al vendedor de barcos: reintentando")
        return false
    end
    local CommF2 = Leviathan_CommF()
    if CommF2 then
        pcall(function()
            local boatName = (_G.SoloSeaFarm and _G.SoloSeaBoat) or "Beast Hunter"
            CommF2:InvokeServer("BuyBoat", boatName)
        end)
    end
    task.wait(1)
    DebugDumpBoats()
    print("[DEBUG] BuyOwnBoat llamó a BuyBoat, esperando el barco nuevo")
    return true
end
function NearestPlayerDistance(boat)
    local _, hrp = GetCharacterParts()
    if not hrp then
        return math.huge
    end
    local Min = math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local OnThisBoat = hum and hum.SeatPart ~= nil and boat ~= nil and hum.SeatPart:IsDescendantOf(boat)
                if not OnThisBoat then
                    local d = (root.Position - hrp.Position).Magnitude
                    if d < Min then
                        Min = d
                    end
                end
            end
        end
    end
    return Min
end
local LastRebuyAt = 0
local function RebuyBoatAndBoard()
    LastRebuyAt = os.clock()
    if _G.RJR_Resetting then
        SetStatus("Reinicio en curso: espero para comprar barco")
        return nil, nil
    end
    if OwnBoatUnusable(LocalPlayer, false) then
        SetStatus("Barco viejo inservible: espero el reinicio para recomprar")
        return nil, nil
    end
    SetStatus("El barco desapareció: vuelo a comprar otro")
    BuyOwnBoat()
    local SpawnStart = os.clock()
    while _G.AutoLeviathanFull and os.clock() - SpawnStart < 30 do
        local b3 = GetOwnBoat()
        local s3 = b3 and b3:FindFirstChild("VehicleSeat")
        if b3 and s3 then
            if BoardSeatRetry(s3) then
                SetStatus("Barco nuevo comprado: esperando a los compañeros")
                return b3, s3
            end
        end
        task.wait(0.5)
    end
    DebugDumpBoats()
    print("[DEBUG] RebuyBoatAndBoard: no apareció barco nuevo en 30 s")
    return nil, nil
end
local LastSailAt = 0
local CruiseCheckPos = nil
local CruiseCheckAt = 0
local CruiseStalls = 0
local CruiseToB = true
local function SailBoatStream(seat, speed)
    speed = speed or _G.BoatSpeed or 180
    if not seat or not seat.Parent then
        task.wait()
        return false
    end
    if NavigationOwner then
        pcall(function() seat.Throttle, seat.ThrottleFloat = 0, 0 end)
        task.wait(0.1)
        return true
    end
    LastSailAt = os.clock()
    local dt = RunService.Heartbeat:Wait() or (1 / 60)
    local _, hrp = GetCharacterParts()
    if not hrp or not seat.Parent then
        return false
    end
    if (seat.Position or hrp.Position).Y < 0 then
        SetStatus("Barco hundido (Y<0): lo abandono y compro otro")
        pcall(function()
            if seat.Parent then
                _G.RJR_AbandonedBoats[seat.Parent] = true
                print("[Leviathan] Barco con Y<0 abandonado: " .. seat.Parent.Name)
            end
        end)
        Unseat()
        CruiseCheckPos = nil
        if _G.RespawnRebuy and _G.RJR_ResetCharacterAtTiki then
            task.spawn(_G.RJR_ResetCharacterAtTiki, "Barco hundido (Y<0)")
        end
        return false
    end
    local pos = hrp.Position
    local target = _G.CruiseReturn and (CruiseToB and CruiseWP_B or CruiseWP_A) or CruiseWP_Far
    local zone = target.Position
    local flat = Vector3.new(zone.X - pos.X, 0, zone.Z - pos.Z)
    local dist = flat.Magnitude
    if _G.CruiseReturn and dist <= SailArriveDist then
        CruiseToB = not CruiseToB
        target = CruiseToB and CruiseWP_B or CruiseWP_A
        zone = target.Position
        flat = Vector3.new(zone.X - pos.X, 0, zone.Z - pos.Z)
        dist = flat.Magnitude
    end
    if os.clock() - CruiseCheckAt >= 15 then
        if CruiseCheckPos
            and Vector3.new(pos.X - CruiseCheckPos.X, 0, pos.Z - CruiseCheckPos.Z).Magnitude < 200 then
            CruiseStalls = CruiseStalls + 1
            if CruiseStalls >= 2 then
                CruiseStalls = 0
                CruiseCheckPos = nil
                CruiseCheckAt = os.clock()
                if _G.RJR_RecoverLock then
                    _G.RJR_RecoverLock("el barco no avanza")
                end
            else
                SetStatus("Crucero atascado: bajo y vuelvo a subir para reiniciar")
                Unseat()
                task.wait(0.3)
                if seat.Parent then
                    BoardSeatRetry(seat, 10)
                end
                CruiseCheckPos = nil
            end
        else
            CruiseStalls = 0
            CruiseCheckPos = pos
        end
        CruiseCheckAt = os.clock()
    end
    local dir = flat.Unit
    local step = math.min(dist, speed * dt)
    local np = pos + dir * step
    local lockY = _G.BoatHeight or 100
    pcall(function()
        hrp.CFrame = CFrame.lookAt(Vector3.new(np.X, lockY, np.Z),
            Vector3.new(np.X, lockY, np.Z - 1), Vector3.new(0, 1, 0))
        hrp.AssemblyLinearVelocity = Vector3.zero
    end)
    return true
end
function SailBoatTurn(seat, targetPos, speed, FixedY)
    if not seat or not seat.Parent then
        task.wait()
        return
    end
    if NavigationOwner then
        pcall(function() seat.Throttle, seat.ThrottleFloat = 0, 0 end)
        task.wait(0.1)
        return
    end
    speed = speed or _G.BoatSpeed or 180
    local pos = seat.Position
    local flat = Vector3.new(targetPos.X - pos.X, 0, targetPos.Z - pos.Z)
    if flat.Magnitude < 0.5 then
        task.wait()
        return
    end
    LastSailAt = os.clock()
    local dt = RunService.Heartbeat:Wait() or 1 / 60
    local yaw = math.atan2(flat.X, flat.Z) + math.pi
    local move = flat.Unit * speed * dt
    local newPos = seat.Position + move
    seat.CFrame = CFrame.new(newPos.X, FixedY or seat.Position.Y, newPos.Z) * CFrame.Angles(0, yaw, 0)
end
local SeaAPI = { SearchRange = 4000 }
do
local Sea_MobStillAlive
local SEA_EVENT_OPTIONS = {
    "Shark",
    "Piranha",
    "Fish Crew Member",
    "Terrorshark",
    "Sea Beast",
    "Ghost Ship",
    "Pirate Brigade Ship",
    "Pirate Grand Brigade Ship",
    "Pirate Basic Ship",
}
local SEA_EVENT_OPTIONS_BY_MOB = {
    ["Shark"] = "Shark",
    ["Piranha"] = "Piranha",
    ["Fish Crew Member"] = "Fish Crew Member",
    ["Terrorshark"] = "Terrorshark",
    ["SeaBeast1"] = "Sea Beast",
    ["FishBoat"] = "Ghost Ship",
    ["PirateBrigade"] = "Pirate Brigade Ship",
    ["PirateGrandBrigade"] = "Pirate Grand Brigade Ship",
    ["PirateBasic"] = "Pirate Basic Ship",
}
local function Sea_NormalizeSelection(Value, FromDropdown)
    local Raw = {}
    if type(Value) == "table" then
        local HasBooleanMap = FromDropdown == true
        for Key, Flag in pairs(Value) do
            if type(Key) == "string" and type(Flag) == "boolean" then
                HasBooleanMap = true
                break
            end
        end
        if HasBooleanMap then
            for Key, Flag in pairs(Value) do
                if Flag == true and type(Key) == "string" then
                    Raw[#Raw + 1] = Key
                end
            end
        else
            for _, Name in ipairs(Value) do
                if type(Name) == "string" and Name ~= "" then
                    Raw[#Raw + 1] = Name
                end
            end
            for _, Flag in pairs(Value) do
                if type(Flag) == "string" and Flag ~= "" then
                    Raw[#Raw + 1] = Flag
                end
            end
        end
    elseif type(Value) == "string" and Value ~= "" then
        Raw[1] = Value
    end
    local Seen, Out = {}, {}
    for _, Name in ipairs(Raw) do
        if not Seen[Name] and table.find(SEA_EVENT_OPTIONS, Name) then
            Seen[Name] = true
            Out[#Out + 1] = Name
        end
    end
    return Out
end
local function Sea_HasRawSelection(Value, FromDropdown)
    if type(Value) == "string" then
        return Value ~= ""
    end
    if type(Value) == "table" then
        local HasBooleanMap = FromDropdown == true
        for Key, Flag in pairs(Value) do
            if type(Key) == "string" and type(Flag) == "boolean" then
                HasBooleanMap = true
                break
            end
        end
        for Key, Flag in pairs(Value) do
            if HasBooleanMap then
                if type(Key) == "string" and Flag == true then return true end
            elseif (type(Key) == "number" and ((type(Flag) == "string" and Flag ~= "") or Flag == true))
                or (type(Key) == "string" and (Flag == true or (type(Flag) == "string" and Flag ~= ""))) then
                return true
            end
        end
    end
    return false
end
local SeaSelectionInvalid = #Sea_NormalizeSelection(_G.HuntSelectEvents) == 0
    and Sea_HasRawSelection(_G.HuntSelectEvents)
SeaAPI.SetSelection = function(Value)
    local Clean = Sea_NormalizeSelection(Value, true)
    SeaSelectionInvalid = #Clean == 0 and Sea_HasRawSelection(Value, true)
    _G.HuntSelectEvents = Clean
end
local function Sea_SelectionSet()
    if SeaSelectionInvalid then
        return {}
    end
    local RawSelection = _G.HuntSelectEvents
    local Clean = Sea_NormalizeSelection(RawSelection)
    if #Clean == 0 then
        if type(RawSelection) == "string" and RawSelection ~= "" then
            return {}
        end
        if type(RawSelection) == "table" then
            for Key, Flag in pairs(RawSelection) do
                if (type(Key) == "number" and type(Flag) == "string" and Flag ~= "")
                    or (type(Key) == "string" and (Flag == true or (type(Flag) == "string" and Flag ~= ""))) then
                    return {}
                end
            end
        end
        return nil
    end
    local Set = {}
    for _, Name in ipairs(Clean) do
        Set[Name] = true
    end
    return Set
end
local function Sea_SelectionAllows(MobName)
    local Option = SEA_EVENT_OPTIONS_BY_MOB[MobName]
    local Set = Sea_SelectionSet()
    if Set == nil then
        return true
    end
    return Option ~= nil and Set[Option] == true
end
local function Sea_Mob(MaxDistance, Exclude, Origin)
    MaxDistance = MaxDistance or SeaAPI.SearchRange
    local Ref = Origin or HRP
    if not Origin and not _G.SoloSeaFarm then
        local boat = (_G.Mode == "Capitán") and GetOwnBoat() or GetCaptainBoat()
        local seat = boat and boat:FindFirstChild("VehicleSeat")
        Ref = seat or Ref
    end
    local Enemies = workspace:FindFirstChild("Enemies")
    local SeaBeasts = workspace:FindFirstChild("SeaBeasts")
    local MobList = {
        {Name = "Terrorshark", ConfigName = "Terrorshark", Folder = Enemies, Skill = false},
        {Name = "Piranha", ConfigName = "Piranha", Folder = Enemies, Skill = false},
        {Name = "Shark", ConfigName = "Shark", Folder = Enemies, Skill = false},
        {Name = "Fish Crew Member", ConfigName = "Fish Crew Member", Folder = Enemies, Skill = false},
        {Name = "FishBoat", ConfigName = "Ghost Ship", Folder = Enemies, Skill = true},
        {Name = "PirateBrigade", ConfigName = "Pirate Brigade Ship", Folder = Enemies, Skill = true},
        {Name = "PirateGrandBrigade", ConfigName = "Pirate Grand Brigade Ship", Folder = Enemies, Skill = true},
        {Name = "PirateBasic", ConfigName = "Pirate Basic Ship", Folder = Enemies, Skill = true},
        {Name = "SeaBeast1", ConfigName = "Sea Beast", Folder = SeaBeasts, Skill = true},
    }
    local SelectedSet = Sea_SelectionSet()
    local Best, BestRoot, BestSkill, BestDist = nil, nil, false, MaxDistance
    for _, Data in ipairs(MobList) do
        local IsSelected = SelectedSet and SelectedSet[Data.ConfigName] == true
        local AllowTarget = IsSelected or SelectedSet == nil
        if AllowTarget and Data.Folder then
            for _, Mob in ipairs(Data.Folder:GetChildren()) do
                if Mob.Name == Data.Name and not (Exclude and Exclude[Mob]) then
                    local Alive = Sea_MobStillAlive(Mob)
                    local Root = Mob:FindFirstChild("HumanoidRootPart")
                        or Mob:FindFirstChild("RootPart")
                        or Mob.PrimaryPart
                        or Mob:FindFirstChild("Head")
                        or Mob:FindFirstChildWhichIsA("BasePart", true)
                    if Alive and Root and Root.Position and Ref then
                        local Dist = (Root.Position - Ref.Position).Magnitude
                        if Dist < BestDist then
                            Best, BestRoot, BestSkill, BestDist = Mob, Root, Data.Skill == true, Dist
                        end
                    end
                end
            end
        end
    end
    return Best, BestRoot, BestSkill
end
Sea_MobStillAlive = function(Mob)
    if not Mob or not Mob.Parent then
        return false
    end
    local Health = Mob:FindFirstChild("Health")
    if Health and Health:IsA("ValueBase") and Health.Value <= 0 then
        return false
    end
    local Humanoid = Mob:FindFirstChildOfClass("Humanoid")
    if Humanoid and Humanoid.Health <= 0 then
        return false
    end
    return (Health ~= nil and Health:IsA("ValueBase")) or (Humanoid ~= nil)
end
local FaceTargetCF = (function()
    local Cached = { model = nil, part = nil, at = 0 }
    return function(standPos, model)
        if not model or not model.Parent or model:IsA("BasePart") then
            return nil
        end
        local now = os.clock()
        if Cached.model ~= model or now - Cached.at > 2 then
            Cached.model, Cached.at, Cached.part = model, now, nil
            local best, bestDist = nil, nil
            local stack, visited = { model }, 0
            while #stack > 0 and visited < 150 do
                local node = table.remove(stack)
                for _, child in ipairs(node:GetChildren()) do
                    visited = visited + 1
                    if child:IsA("BasePart") then
                        local flat = Vector3.new(child.Position.X - standPos.X, 0, child.Position.Z - standPos.Z)
                        local d = flat.Magnitude
                        if d > 1 and (bestDist == nil or d < bestDist) then
                            best, bestDist = child, d
                        end
                    elseif child:IsA("Model") then
                        stack[#stack + 1] = child
                    end
                end
            end
            Cached.part = best
        end
        local part = Cached.part
        if not part or not part.Parent then
            return nil
        end
        local flat = Vector3.new(part.Position.X - standPos.X, 0, part.Position.Z - standPos.Z)
        if flat.Magnitude < 1 then
            return nil
        end
        return CFrame.lookAt(standPos, standPos + flat.Unit)
    end
end)()
local function Sea_Stand(Mob, Root)
    if not Root then
        return nil
    end
    local standPos
    if Mob.Parent and Mob.Parent.Name == "SeaBeasts" then
        standPos = Vector3.new(Root.Position.X, 120, Root.Position.Z)
    else
        standPos = Root.Position + Vector3.new(0, _G.FruitM1 and 10 or 40, 0)
    end
    return FaceTargetCF(standPos, Mob) or CFrame.new(standPos)
end
local function Sea_EventRoot(Mob)
    if not Mob then
        return nil
    end
    return Mob:FindFirstChild("HumanoidRootPart")
        or Mob:FindFirstChild("RootPart")
        or Mob.PrimaryPart
        or Mob:FindFirstChild("Head")
        or Mob:FindFirstChildWhichIsA("BasePart", true)
end
local ShootGunEvent = nil
local Validator2 = nil
local shootFunc, idx, dragonReady = nil, {}, false
local LIMB_PARTS = {
    "Head", "UpperTorso", "LowerTorso",
    "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
    "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
    "HumanoidRootPart"
}
local VALID_SEA_ENEMIES = {
    "Terrorshark", "Shark", "Piranha",
    "Fish Crew Member", "Haunted Crew Member",
    "FishBoat", "PirateBrigade", "PirateGrandBrigade"
}
local function getRandomLimb(character)
    if not character then
        return nil
    end
    local available = {}
    for _, name in ipairs(LIMB_PARTS) do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            available[#available + 1] = part
        end
    end
    if #available == 0 then
        return character:FindFirstChild("HumanoidRootPart")
    end
    return available[math.random(1, #available)]
end
local function initDragon()
    if dragonReady then
        return
    end
    local success = pcall(function()
        local cc = require(RS:WaitForChild("Controllers"):WaitForChild("CombatController"))
        for _, v in ipairs(debug.getupvalues(cc.Attack)) do
            if type(v) == "function" then
                for i, uv in ipairs(debug.getupvalues(v)) do
                    if uv == 727595 then
                        shootFunc = v
                        idx = { u25 = i - 3, u21 = i - 2, u24 = i - 1, u20 = i, u22 = i + 1, u23 = i + 2, u26 = i + 3 }
                        break
                    end
                end
                if shootFunc then
                    break
                end
            end
        end
    end)
    if success and shootFunc then
        dragonReady = true
    end
end
local function fireShot(pos, hit)
    if not shootFunc or not Validator2 or not ShootGunEvent then
        return
    end
    local u20 = debug.getupvalue(shootFunc, idx.u20)
    local u21 = debug.getupvalue(shootFunc, idx.u21)
    local u22 = debug.getupvalue(shootFunc, idx.u22)
    local u23 = debug.getupvalue(shootFunc, idx.u23)
    local u24 = debug.getupvalue(shootFunc, idx.u24)
    local u25 = debug.getupvalue(shootFunc, idx.u25)
    local u26 = debug.getupvalue(shootFunc, idx.u26)
    local u79 = u25 * u21
    local u80 = (u24 * u21 + u25 * u20) % u22
    u80 = (u80 * u22 + u79) % u23
    u24 = math.floor(u80 / u22)
    u25 = u80 - u24 * u22
    u26 = u26 + 1
    debug.setupvalue(shootFunc, idx.u24, u24)
    debug.setupvalue(shootFunc, idx.u25, u25)
    debug.setupvalue(shootFunc, idx.u26, u26)
    if RJR_AimBegin then
        RJR_AimBegin(hit)
    end
    Validator2:FireServer(math.floor(u80 / u23 * 16777215), u26)
    ShootGunEvent:FireServer(pos, { hit })
    if RJR_AimEndSoon then
        RJR_AimEndSoon(0.3)
    end
end
local SeaBoatModelsCache, SeaBoatModelsAt
local function getAllPlayerBoatModels()
    local now = os.clock()
    if SeaBoatModelsCache and (now - SeaBoatModelsAt) < 0.5 then
        return SeaBoatModelsCache
    end
    local models = {}
    local boats = workspace:FindFirstChild("Boats")
    if boats then
        for _, v in ipairs(boats:GetChildren()) do
            local owner = v:FindFirstChild("Owner")
            if owner and owner.Value and tostring(owner.Value) ~= "" then
                models[v.Name] = true
            end
        end
    end
    SeaBoatModelsCache, SeaBoatModelsAt = models, now
    return models
end
local AttackRange = 450
local SeaTargetCache, SeaTargetAt
local function getClosestSeaTarget()
    local now = os.clock()
    if SeaTargetCache and (now - SeaTargetAt) < 0.2 then
        return SeaTargetCache
    end
    local char = LocalPlayer.Character
    if not char then
        return nil
    end
    local myHRP = char:FindFirstChild("HumanoidRootPart")
    if not myHRP then
        return nil
    end
    local best, bestDist = nil, AttackRange
    local playerBoats = getAllPlayerBoatModels()
    local seaBeasts = workspace:FindFirstChild("SeaBeasts")
    if seaBeasts then
        for _, e in ipairs(seaBeasts:GetChildren()) do
            local hrp = e:FindFirstChild("HumanoidRootPart")
            local hp = e:FindFirstChild("Health")
            if hrp and hp and hp:IsA("ValueBase") and hp.Value > 0 and hrp.Position.Y > -500 then
                local dist = (hrp.Position - myHRP.Position).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    best = hrp
                end
            end
        end
    end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, e in ipairs(enemies:GetChildren()) do
            if table.find(VALID_SEA_ENEMIES, e.Name) and not playerBoats[e.Name]
            and Sea_SelectionAllows(e.Name) then
                local engine = e:FindFirstChild("Engine")
                local isBoat = engine and e:FindFirstChild("VehicleSeat")
                if isBoat then
                    local hp = e:FindFirstChild("Health")
                    if hp and hp:IsA("ValueBase") and hp.Value > 0 then
                        local dist = (engine.Position - myHRP.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            best = engine
                        end
                    end
                else
                    local hrp = e:FindFirstChild("HumanoidRootPart")
                    local hum = e:FindFirstChildOfClass("Humanoid")
                    if hrp and hum and hum.Health > 0 then
                        local dist = (hrp.Position - myHRP.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            best = getRandomLimb(e) or hrp
                        end
                    end
                end
            end
        end
    end
    SeaTargetCache, SeaTargetAt = best, now
    return best
end
local function StartDragonAttack()
    task.spawn(function()
        while not dragonReady do
            initDragon()
            task.wait(1)
        end
        print("[Dragonstorm] listo")
        while _G.DragonGunFarm do
            pcall(function()
                if not ShootGunEvent then
                    local modules = RS:FindFirstChild("Modules")
                    local net = modules and modules:FindFirstChild("Net")
                    ShootGunEvent = net and net:FindFirstChild("RE/ShootGunEvent")
                end
                if not Validator2 then
                    local remotes = RS:FindFirstChild("Remotes")
                    Validator2 = remotes and remotes:FindFirstChild("Validator2")
                end
                if not ShootGunEvent or not Validator2 then
                    return
                end
                if not _G.AutoLeviathanFull then
                    return
                end
                if not _G.DragonGunLeviathan and AttackModel and AttackModel.Parent
                    and (AttackModel.Name == "Leviathan Segment" or AttackModel.Name == "Leviathan") then
                    return
                end
                local target = getClosestSeaTarget()
                if not target then
                    return
                end
                local owner = target:FindFirstAncestorWhichIsA("Model")
                if owner and (owner.Name == "Leviathan Segment" or owner.Name == "Leviathan") then
                    if not _G.DragonGunLeviathan then
                        return
                    end
                    local seen = _G.RJR_LevSeenAt
                    if not seen or os.clock() - seen < 10 then
                        return
                    end
                end
                local char = LocalPlayer.Character
                if not char then
                    return
                end
                local tool = char:FindFirstChildOfClass("Tool")
                if not tool or tool.Name ~= "Dragonstorm" then
                    if not IsOnBoat() then
                        Equip_Auto("Dragonstorm")
                    end
                    return
                end
                fireShot(target.Position, target)
            end)
            task.wait()
        end
    end)
end
local function FightSeaEvent(Mob, Root, Skill, ShouldBreak)
    local start = os.clock()
    local function CurrentStand()
        if not Sea_MobStillAlive(Mob) then
            return nil
        end
        local r = Sea_EventRoot(Mob)
        if not r then
            return nil
        end
        return Sea_Stand(Mob, r)
    end
    while _G.AutoLeviathanFull and NavigationOwner ~= "set-spawn" and os.clock() - start < 600 do
        if ShouldBreak and ShouldBreak() then
            SetStatus("El capitán volvió al barco: dejo de pelear y vuelvo")
            break
        end
        if not Sea_SelectionAllows(Mob and Mob.Name) then
            SetStatus(T("hunt.skip.unselected"))
            break
        end
        if not Character or not HRP or not HD or HD.Health <= 0 then
            break
        end
        if not Mob or not Mob.Parent or not Sea_MobStillAlive(Mob) then
            if Mob then
                SetStatus("Evento marino derrotado: " .. Mob.Name)
            end
            break
        end
        SetStatus("Farmeo marino: " .. Mob.Name .. " (llevo " .. math.floor(os.clock() - start) .. " s)")
        AttackModel = Mob
        AttackStandFn = CurrentStand
        local _, _, humSE = GetCharacterParts()
        if humSE and SeatAttached(humSE) then
            SetStatus("Farmeo marino: comprobando salir del asiento")
            ForceUnseat(5)
        end
        local Stand = CurrentStand()
        if Stand then
            local _, hrpNow = GetCharacterParts()
            if hrpNow and (Stand.Position - hrpNow.Position).Magnitude > 10 then
                _tp(CurrentStand, function()
                    return (not _G.AutoLeviathanFull) or (not Mob or not Mob.Parent)
                        or (not Sea_MobStillAlive(Mob)) or (ShouldBreak and ShouldBreak())
                end)
            end
            if not Sea_MobStillAlive(Mob) then
                SetStatus("Evento marino derrotado: " .. Mob.Name)
                break
            end
            FightTarget = { CF = Stand, At = os.clock() }
        end
        if not IsOnBoat() then
            if _G.DragonGunFarm then
                Equip_Auto("Dragonstorm")
            elseif Stand and HRP then
                local Distance = (Stand.Position - HRP.Position).Magnitude
                local RootNow = Sea_EventRoot(Mob)
                local MobUp = (RootNow and RootNow.Position and RootNow.Position.Y or 0) >= -600
                if Skill and Distance <= 80 and MobUp then
                    pcall(CoolDown_Auto)
                else
                    Equip_Auto(_G.SelectWeapon or "Sword")
                end
            end
        end
        Haki_Auto()
        task.wait(0.05)
    end
    ReleaseFightHold(CurrentStand)
    AttackModel = nil
    AttackStandFn = nil
    FightTarget = nil
    task.wait(0.3)
end
local function Leviathan_IsDead(model)
    local Hum = model:FindFirstChildOfClass("Humanoid")
    if Hum and Hum.Health <= 0 then
        return true
    end
    local Health = model:FindFirstChild("Health")
    if Health and (Health:IsA("NumberValue") or Health:IsA("IntValue")) and Health.Value <= 0 then
        return true
    end
    return false
end
local function Leviathan_GetHP(model)
    if not model then
        return nil
    end
    local Hum = model:FindFirstChildOfClass("Humanoid")
    if Hum then
        return Hum.Health
    end
    local Health = model:FindFirstChild("Health")
    if Health and (Health:IsA("NumberValue") or Health:IsA("IntValue")) then
        return Health.Value
    end
    return nil
end
local function Leviathan_RootPart(model)
    if not model then
        return nil
    end
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("RootPart")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart")
end
local LeviathanFindCache
local LeviathanFindCacheAt = 0
local function Leviathan_Find()
    local now = os.clock()
    if LeviathanFindCache and (now - LeviathanFindCacheAt) < 0.25 then
        return LeviathanFindCache[1], LeviathanFindCache[2]
    end
    local SeaBeasts = workspace:FindFirstChild("SeaBeasts")
    if not SeaBeasts then
        LeviathanFindCache, LeviathanFindCacheAt = nil, now
        return nil, nil
    end
    local foundModel, foundPart = nil, nil
    for _, model in ipairs(SeaBeasts:GetChildren()) do
        if model.Name == "Leviathan Segment" and not Leviathan_IsDead(model) then
            local part = Leviathan_RootPart(model)
            if part then
                foundModel, foundPart = model, part
                break
            end
        end
    end
    if not foundModel then
        local leviathan = SeaBeasts:FindFirstChild("Leviathan")
        if leviathan then
            local part = Leviathan_RootPart(leviathan)
            if part and not Leviathan_IsDead(leviathan) then
                foundModel, foundPart = leviathan, part
            end
        end
    end
    LeviathanFindCache, LeviathanFindCacheAt = {foundModel, foundPart}, now
    return foundModel, foundPart
end
local function Leviathan_SegmentsExist()
    return Leviathan_Find() ~= nil
end
local function Leviathan_Stand(model, part)
    local Root = model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("RootPart")
        or model.PrimaryPart
        or model:FindFirstChild("Head")
        or part
    if not Root then
        return nil
    end
    local standPos = Vector3.new(Root.Position.X, Root.Position.Y + 75, Root.Position.Z)
    return FaceTargetCF(standPos, model) or CFrame.new(standPos)
end
local LeviathanWaitDone = false
local LeviathanPartsAt = nil
task.spawn(function()
    local LastSeenAt = os.clock()
    while true do
        task.wait(0.5)
        if Leviathan_Find() then
            LastSeenAt = os.clock()
            if not LeviathanPartsAt then
                LeviathanPartsAt = LastSeenAt
            end
            _G.RJR_LevSeenAt = LeviathanPartsAt
        elseif os.clock() - LastSeenAt > 15 then
            LeviathanWaitDone = false
            LeviathanPartsAt = nil
            _G.RJR_LevSeenAt = nil
        end
    end
end)
local function FightLeviathan(ShouldBreak, WaitSec)
    local model, part = Leviathan_Find()
    if not model then
        return false
    end
    if not LeviathanWaitDone then
        WaitSec = WaitSec or 10
        local Since = LeviathanPartsAt or os.clock()
        local Aborted = false
        while _G.AutoLeviathanFull and os.clock() - Since < WaitSec do
            if ShouldBreak and ShouldBreak() then
                Aborted = true
                break
            end
            SetStatus("El Leviathan apareció: ataco en " .. string.format("%.1f", WaitSec - (os.clock() - Since)) .. " s")
            task.wait(0.2)
        end
        LeviathanWaitDone = not Aborted
    end
    local Killed = false
    local start = os.clock()
    local LastFind = 0
    local MissingSince = nil
    local MissingGrace = 15
    while _G.AutoLeviathanFull and NavigationOwner ~= "set-spawn" and os.clock() - start < 900 do
        if ShouldBreak and ShouldBreak() then
            break
        end
        if not Character or not HRP or not HD or HD.Health <= 0 then
            break
        end
        local HeartMap = workspace:FindFirstChild("Map")
        if HeartMap and HeartMap:FindFirstChild("FrozenHeart") then
            Killed = true
            SetStatus("Corazón detectado: continúo con el enganche")
            break
        end
        local _, _, humNow = GetCharacterParts()
        if humNow and SeatAttached(humNow) then
            SetStatus("Pelea a pie: comprobando salir del asiento")
            if not ForceUnseat(20) then
                SetStatus("No consigo bajarme: salgo de este combate")
                break
            end
        end
        if os.clock() - LastFind >= 0.4 then
            LastFind = os.clock()
            model, part = Leviathan_Find()
            if model then
                MissingSince = nil
                if Leviathan_IsDead(model) then
                    Killed = true
                    break
                end
            else
                MissingSince = MissingSince or os.clock()
                if os.clock() - MissingSince >= MissingGrace then
                    Killed = true
                    break
                end
            end
        end
        if not model then
            SetStatus("Leviathan no encontrado por ahora: sigo esperando")
            AttackModel = nil
            AttackStandFn = nil
            FightTarget = nil
            task.wait(0.2)
        else
            local MyHP = HD and HD.Health
            local MaxHP = (HD and HD.MaxHealth) or 0
            local LowHP = math.min(3000, MaxHP * 0.3)
            local SafeHP = math.min(5000, MaxHP * 0.7)
            if MyHP and MyHP < LowHP then
                SetStatus("Vida baja: subo a evadir (" .. string.format("%.0f", MyHP) .. ")")
                local _, hrp = GetCharacterParts()
                local FleeY = hrp and (math.max(hrp.Position.Y, WATER_HOLD_Y) + 1050) or nil
                AttackModel, AttackStandFn, FightTarget = nil, nil, nil
                ClearHover()
                if hrp and FleeY then
                    HoldCFrame = CFrame.new(hrp.Position.X, FleeY, hrp.Position.Z)
                end
                local EscStart = os.clock()
                while _G.AutoLeviathanFull and NavigationOwner ~= "set-spawn" and os.clock() - EscStart < 600 do
                    if ShouldBreak and ShouldBreak() then
                        break
                    end
                    if not Character or not HRP or not HD or HD.Health <= 0 then
                        break
                    end
                    model, part = Leviathan_Find()
                    if not model then
                        break
                    end
                    local H = HD and HD.Health
                    if H and H >= SafeHP then
                        SetStatus("Vida recuperada: sigo atacando")
                        break
                    end
                    local _, hrp2 = GetCharacterParts()
                    local _, _, hum2 = GetCharacterParts()
                    if hum2 and SeatAttached(hum2, hrp2) then
                        StandUpFromSeat(hum2.SeatPart, hum2, hrp2)
                    end
                    if hrp2 and FleeY then
                        AttackModel, AttackStandFn = nil, nil
                        LiveHoldFn = nil
                        HoldCFrame = CFrame.new(hrp2.Position.X, FleeY, hrp2.Position.Z)
                    end
                    task.wait(0.2)
                end
                task.wait(0.5)
            end
            if model then
                local _, _, humPre = GetCharacterParts()
                if humPre and SeatAttached(humPre) then
                    SetStatus("Sigo sentado antes de atacar: me bajo a la fuerza")
                    ForceUnseat(5)
                end
                local HPNow = Leviathan_GetHP(model)
                SetStatus("Atacando al Leviathan: " .. model.Name .. (HPNow and (" - vida " .. string.format("%.0f", HPNow)) or ""))
                local function CurrentStand()
                    if not model.Parent or Leviathan_IsDead(model) then
                        return nil
                    end
                    local _, p = Leviathan_Find()
                    return Leviathan_Stand(model, p or part)
                end
                AttackModel = model
                AttackStandFn = CurrentStand
                local Stand = CurrentStand()
                if Stand then
                    local _, hrpNow = GetCharacterParts()
                    if not hrpNow or (Stand.Position - hrpNow.Position).Magnitude > 10 then
                        _tp(CurrentStand, function()
                            return (not _G.AutoLeviathanFull) or (not model or not model.Parent)
                                or (ShouldBreak and ShouldBreak())
                        end)
                    end
                    FightTarget = { CF = Stand, At = os.clock() }
                end
                if _G.DragonGunLeviathan and CheckItem("Dragonstorm") then
                    initDragon()
                    if not HasDragonstormEquipped() then
                        Equip_Auto("Dragonstorm")
                    end
                    local target = getClosestSeaTarget()
                    if target then
                        fireShot(target.Position, target)
                    end
                else
                    local Distance = Stand and (Stand.Position - HRP.Position).Magnitude or 0
                    if Distance <= 80 then
                        pcall(CoolDown_Auto)
                    else
                        Equip_Auto(_G.SelectWeapon or "Sword")
                    end
                end
                Haki_Auto()
            end
        end
        task.wait(0.05)
    end
    ReleaseFightHold()
    return Killed
end
SeaAPI.Sea_Mob = Sea_Mob
SeaAPI.Sea_MobStillAlive = Sea_MobStillAlive
SeaAPI.Sea_Stand = Sea_Stand
SeaAPI.StartDragonAttack = StartDragonAttack
SeaAPI.InitDragon = initDragon
SeaAPI.FightSeaEvent = FightSeaEvent
SeaAPI.Leviathan_IsDead = Leviathan_IsDead
SeaAPI.Leviathan_GetHP = Leviathan_GetHP
SeaAPI.Leviathan_Find = Leviathan_Find
SeaAPI.Leviathan_SegmentsExist = Leviathan_SegmentsExist
SeaAPI.Leviathan_Stand = Leviathan_Stand
SeaAPI.FightLeviathan = FightLeviathan
SeaAPI.SeaEventOptions = SEA_EVENT_OPTIONS
SeaAPI.NormalizeSelection = Sea_NormalizeSelection
do
    local RawSelection = _G.HuntSelectEvents
    local CleanSelection = Sea_NormalizeSelection(RawSelection)
    local Dirty = type(RawSelection) ~= "table" or #RawSelection ~= #CleanSelection
    if not Dirty then
        for Index, Name in ipairs(CleanSelection) do
            if RawSelection[Index] ~= Name then
                Dirty = true
                break
            end
        end
    end
    if Dirty then
        _G.HuntSelectEvents = CleanSelection
        SaveConfig()
    end
end
end
_G.RJR_BoatDeadArmed = true
_G.RJR_BoatDeadMonitorRunning = false
_G.RJR_Resetting = false
_G.RJR_LeviathanPresent = function()
    local MapL = workspace:FindFirstChild("Map")
    if not MapL then
        return SeaAPI.Leviathan_SegmentsExist()
    end
    if MapL:FindFirstChild("LeviathanGate") or MapL:FindFirstChild("FrozenHeart") then
        return true
    end
    return SeaAPI.Leviathan_SegmentsExist()
end
_G.RJR_NEAR_DEALER_RANGE = 5000
_G.RJR_NearBoatDealer = function(range)
    local _, hrp = GetCharacterParts()
    if not hrp then
        return false
    end
    local Limit = range or _G.RJR_NEAR_DEALER_RANGE
    return (hrp.Position - BoatDealerCF.Position).Magnitude <= Limit
end
_G.RJR_ResetCharacterAtTiki = function(reason, force)
    if _G.RJR_Resetting then
        return
    end
    if _G.RJR_LeviathanPresent() then
        SetStatus("Leviathan, puerta o corazón presentes: no reinicio")
        return
    end
    if not force and _G.RJR_NearBoatDealer() then
        SetStatus("Cerca del vendedor de barcos: compro barco sin reiniciar")
        return
    end
    _G.RJR_Resetting = true
    _G.RJR_ResetStartedAt = os.clock()
    local ok, err = pcall(function()
        local WaitStart = os.clock()
        while _G.AutoLeviathanFull and os.clock() - WaitStart < 120 do
            if _G.RJR_LeviathanPresent() then
                break
            end
            local _, hrpNow, humNow = GetCharacterParts()
            if not humNow or humNow.Health <= 0 then
                break
            end
            local M = select(1, SeaAPI.Sea_Mob(1200, nil, hrpNow))
            if not M then
                break
            end
            SetStatus(reason .. ": esperando a terminar el evento marino")
            task.wait(1)
        end
        if _G.RJR_LeviathanPresent() then
            SetStatus("Leviathan, puerta o corazón presentes: no reinicio")
            return
        end
        SetStatus(reason .. ": reiniciando en Tiki para comprar barco")
        pcall(Unseat)
        local CommF2 = Leviathan_CommF()
        if CommF2 then
            task.spawn(function()
                pcall(function()
                    CommF2:InvokeServer("SetLastSpawnPoint", "Tiki")
                end)
            end)
            task.wait(0.2)
        end
        if _G.RJR_LeviathanPresent() then
            SetStatus("Leviathan, puerta o corazón presentes: no reinicio")
            return
        end
        local CharBefore = LocalPlayer.Character
        local _, _, hum = GetCharacterParts()
        if hum and hum.Health > 0 then
            pcall(function()
                hum.Health = 0
            end)
        end
        local Deadline = os.clock() + 20
        local LastKillTry = os.clock()
        local KillTries = 0
        local Respawned = false
        while os.clock() < Deadline do
            local CharNow, h, hm = GetCharacterParts()
            if CharNow and h and hm and hm.Health > 0 then
                if CharNow ~= CharBefore then
                    Respawned = true
                    break
                end
                if os.clock() - LastKillTry > 3 and KillTries < 3 then
                    KillTries = KillTries + 1
                    LastKillTry = os.clock()
                    pcall(function()
                        hm.Health = 0
                    end)
                    if KillTries >= 2 and CharNow.BreakJoints then
                        pcall(function()
                            CharNow:BreakJoints()
                        end)
                    end
                end
            end
            task.wait(0.2)
        end
        if not Respawned then
            print("[Leviathan] El reinicio no confirmó el respawn (intentos de muerte: " .. KillTries .. ")")
        end
        _G.RJR_ResetFailed = (not Respawned) and os.clock() or nil
        for _, boat in ipairs(OwnedBoatsOf(LocalPlayer)) do
            _G.RJR_AbandonedBoats[boat] = true
            print("[Leviathan] Reinicio hecho, barco viejo abandonado: " .. boat.Name)
        end
    end)
    _G.RJR_Resetting = false
    _G.RJR_ResetStartedAt = nil
    if not ok then
        print("[Leviathan] Reinicio en Tiki falló: " .. tostring(err))
        SetStatus("El reinicio en Tiki falló: reintentando")
    end
end
_G.RJR_StartBoatDeadMonitor = function()
    if _G.RJR_BoatDeadMonitorRunning then
        return
    end
    _G.RJR_BoatDeadMonitorRunning = true
    _G.RJR_ResetFailed = nil
    task.spawn(function()
        local StartAt = os.clock()
        local SawRealBoat = false
        local BoatGoneSince = nil
        local LastResetAt = -math.huge
        local SawCaptainAlive = false
        local CaptainDownSince = nil
        local CaptainDeathFollowed = false
        local ShortCrewSince = nil
        local CaptainDeathReason = "Capitán muerto"
        local TEAMMATE_RANGE = 5000
        local TEAMMATE_WANTED = 4
        while _G.AutoLeviathanFull do
            if _G.RJR_Resetting and _G.RJR_ResetStartedAt
                and os.clock() - _G.RJR_ResetStartedAt > 200 then
                _G.RJR_Resetting = false
                _G.RJR_ResetStartedAt = nil
                print("[Leviathan] Reinicio colgado: libero el bloqueo")
                SetStatus("El reinicio se quedó colgado: lo libero y sigo")
            end
            local Trigger = nil
            if _G.RespawnRebuy then
                local isCaptain = _G.Mode == "Capitán"
                local target = isCaptain and LocalPlayer or Players:FindFirstChild(_G.FollowTarget)
                local _, hrpSelf, humSelf = GetCharacterParts()
                local SelfAlive = humSelf ~= nil and humSelf.Health > 0
                if target then
                    local Boats = OwnedBoatsOf(target)
                    if #Boats > 0 then
                        SawRealBoat = true
                        BoatGoneSince = nil
                        _G.RJR_ResetFailed = nil
                    elseif SawRealBoat and SelfAlive and not _G.RJR_Resetting then
                        BoatGoneSince = BoatGoneSince or os.clock()
                        if os.clock() - BoatGoneSince >= 10 then
                            Trigger = isCaptain and "Barco desaparecido" or "Barco del capitán desaparecido"
                        end
                    end
                    if not Trigger and OwnBoatUnusable(target, not isCaptain) then
                        Trigger = isCaptain and "Barco destruido (vida 0)" or "Barco del capitán inservible"
                    end
                    if not Trigger and not isCaptain then
                        local CChar = target.Character
                        local CHum = CChar and CChar:FindFirstChildOfClass("Humanoid")
                        local CaptainAlive = CHum ~= nil and CHum.Health > 0
                        if CaptainAlive then
                            SawCaptainAlive = true
                            CaptainDownSince = nil
                            CaptainDeathFollowed = false
                        else
                            CaptainDownSince = CaptainDownSince or os.clock()
                            if not SelfAlive then
                                CaptainDeathFollowed = true
                            else
                                local Needed = 15
                                if CHum ~= nil then
                                    Needed = 1.5
                                elseif SawCaptainAlive then
                                    Needed = 6
                                end
                                if not CaptainDeathFollowed and not _G.RJR_Resetting
                                    and os.clock() - CaptainDownSince >= Needed then
                                    Trigger = CaptainDeathReason
                                end
                            end
                        end
                    end
                    if not Trigger and isCaptain and not _G.SoloSeaFarm and hrpSelf then
                        local boat = GetOwnBoat()
                        local DriverSeat = boat and boat:FindFirstChild("VehicleSeat")
                        if boat and DriverSeat and IsSittingOn(DriverSeat) then
                            local OnBoard = CountTeammatesOnBoat(boat)
                            local Near = CountPlayersNear(hrpSelf.Position, TEAMMATE_RANGE)
                            local CanFill = (#Players:GetPlayers() - 1) >= TEAMMATE_WANTED
                            if OnBoard < TEAMMATE_WANTED and Near < TEAMMATE_WANTED and CanFill
                                and not _G.RJR_Resetting then
                                ShortCrewSince = ShortCrewSince or os.clock()
                                if os.clock() - ShortCrewSince >= 8 then
                                    Trigger = "Faltan compañeros en el barco"
                                end
                            else
                                ShortCrewSince = nil
                            end
                        else
                            ShortCrewSince = nil
                        end
                    end
                end
                if Trigger and _G.RJR_LeviathanPresent and _G.RJR_LeviathanPresent() then
                    Trigger = nil
                end
                if Trigger and _G.RJR_NearBoatDealer and _G.RJR_NearBoatDealer() then
                    Trigger = nil
                end
                if Trigger and _G.RJR_Resetting then
                    Trigger = nil
                end
                if Trigger then
                    local Cooldown = _G.RJR_ResetFailed and 25 or 120
                    if os.clock() - LastResetAt < Cooldown then
                        _G.RJR_BoatDeadArmed = true
                    elseif _G.RJR_BoatDeadArmed and os.clock() - StartAt > 8 then
                        _G.RJR_BoatDeadArmed = false
                        LastResetAt = os.clock()
                        SawRealBoat = true
                        BoatGoneSince = nil
                        CaptainDownSince = nil
                        ShortCrewSince = nil
                        if Trigger == CaptainDeathReason then
                            CaptainDeathFollowed = true
                        end
                        print("[Leviathan] Reinicio por: " .. Trigger)
                        task.spawn(_G.RJR_ResetCharacterAtTiki, Trigger)
                    else
                        _G.RJR_BoatDeadArmed = true
                    end
                else
                    _G.RJR_BoatDeadArmed = true
                end
            else
                SawRealBoat = false
                BoatGoneSince = nil
                SawCaptainAlive = false
                CaptainDownSince = nil
                CaptainDeathFollowed = false
                ShortCrewSince = nil
            end
            task.wait(0.5)
        end
        _G.RJR_BoatDeadMonitorRunning = false
    end)
end
do
local RecoverLock = { running = false, tries = 0, since = 0 }
local function RecoverPositionLock(reason)
    if RecoverLock.running or not _G.AutoLeviathanFull then
        return
    end
    if os.clock() - (RecoverLock.lastAt or 0) < 30 then
        return
    end
    RecoverLock.lastAt = os.clock()
    RecoverLock.running = true
    task.spawn(function()
        local ok = pcall(function()
        local _, _, humNow = GetCharacterParts()
        local Phantom = humNow ~= nil and humNow.SeatPart ~= nil
            and not _G.RJR_SeatConfirmed(humNow.SeatPart)
        if os.clock() - RecoverLock.since > 180 then
            RecoverLock.tries = 0
            RecoverLock.since = os.clock()
        end
        if Phantom then
            RecoverLock.tries = RecoverLock.tries + 1
        end
        AttackModel = nil
        AttackStandFn = nil
        FightTarget = nil
        ClearHover()
        SetStatus("Personaje bloqueado en el sitio (" .. tostring(reason or "?") .. "): lo libero")
        pcall(function()
            local _, _, hum = GetCharacterParts()
            _G.RJR_BreakPhantomSeat(hum and hum.SeatPart or nil)
        end)
        pcall(Unseat)
        local FreedAt = os.clock() + 3
        local Freed = false
        while os.clock() < FreedAt do
            local _, _, hum = GetCharacterParts()
            if not hum then
                Freed = true
                break
            end
            if not hum.Sit and hum.SeatPart == nil then
                Freed = true
                break
            end
            task.wait(0.2)
        end
        if not Freed then
            SetStatus("Personaje bloqueado en el sitio (" .. tostring(reason or "?") .. "): teletransporte forzado")
            pcall(function()
                local _, hrpF, humF = GetCharacterParts()
                if humF then
                    pcall(function()
                        humF.Sit = false
                        humF.PlatformStand = false
                        humF.Jump = true
                        humF:ChangeState(Enum.HumanoidStateType.GettingUp)
                    end)
                end
                if hrpF then
                    hrpF.Anchored = false
                    hrpF.AssemblyLinearVelocity = Vector3.zero
                    hrpF.AssemblyAngularVelocity = Vector3.zero
                    local forced = CFrame.new(hrpF.Position.X, math.max(hrpF.Position.Y, 60) + 80, hrpF.Position.Z)
                    hrpF.CFrame = forced
                    HoldCFrame = forced
                end
            end)
            local ForceAt = os.clock() + 2
            while os.clock() < ForceAt do
                local _, _, humF2 = GetCharacterParts()
                if not humF2 or (not humF2.Sit and humF2.SeatPart == nil) then
                    Freed = true
                    break
                end
                task.wait(0.1)
            end
        end
        if not Freed and _G.AutoLeviathanFull and not _G.RJR_Resetting then
            if _G.RJR_LeviathanPresent and _G.RJR_LeviathanPresent() then
                SetStatus("Sigo bloqueado, pero hay Leviathan/puerta/corazón: no reinicio")
            elseif os.clock() - (RecoverLock.lastResetAt or 0) < 180 then
                SetStatus("Sigo bloqueado: espero antes de volver a reiniciar")
            elseif _G.RJR_ResetCharacterAtTiki then
                RecoverLock.tries = 0
                RecoverLock.since = os.clock()
                RecoverLock.lastResetAt = os.clock()
                SetStatus("Sigo bloqueado: reinicio el personaje en Tiki")
                pcall(_G.RJR_ResetCharacterAtTiki, "Personaje bloqueado", true)
            end
        end
        end)
        if not ok then
            print("[Leviathan] RecoverPositionLock: error, se libera el flag")
        end
        RecoverLock.running = false
    end)
end
_G.RJR_RecoverLock = RecoverPositionLock
task.spawn(function()
    local LastPos, StuckCount, LastRecover = nil, 0, 0
    while true do
        task.wait(1)
        local _, hrp, hum = GetCharacterParts()
        if not _G.AutoLeviathanFull or not hrp or not hum then
            LastPos, StuckCount = nil, 0
        else
            local seat = hum.SeatPart
            local Suspicious = false
            local Distance = nil
            if seat and seat.Parent then
                Distance = (hrp.Position - seat.Position).Magnitude
                Suspicious = not _G.RJR_SeatConfirmed(seat) or hrp.Position.Y < -2
            elseif hum.Sit then
                Suspicious = true
            end
            if Suspicious then
                if LastPos and (hrp.Position - LastPos).Magnitude < 8 then
                    StuckCount = StuckCount + 1
                else
                    StuckCount = 0
                end
                if StuckCount >= 2 and os.clock() - LastRecover > 30 then
                    LastRecover = os.clock()
                    StuckCount = 0
                    RecoverPositionLock(Distance and ("distancia al asiento " .. math.floor(Distance)) or "sentado sin asiento")
                end
            else
                StuckCount = 0
            end
            LastPos = hrp.Position
        end
    end
end)
end
local HARPOON_SPEED = 400
HARPOON_YAW = 0
local HARPOON_PITCH_MIN = math.rad(-10)
local HARPOON_PITCH_MAX = math.rad(45)
function HarpoonSolvePitch(FromPos, ToPos)
    local dy = ToPos.Y - FromPos.Y
    local dx = ToPos.X - FromPos.X
    local dz = ToPos.Z - FromPos.Z
    local R = math.sqrt(dx * dx + dz * dz)
    local Gravity = workspace.Gravity
    if not Gravity or Gravity <= 0 then
        Gravity = 196.2
    end
    local v2 = HARPOON_SPEED * HARPOON_SPEED
    if R < 5 then
        return (dy > 0) and HARPOON_PITCH_MAX or HARPOON_PITCH_MIN
    end
    local Disc = v2 * v2 - Gravity * (Gravity * R * R + 2 * dy * v2)
    if Disc < 0 then
        return HARPOON_PITCH_MAX
    end
    local Root = math.sqrt(Disc)
    local Low = math.atan2(v2 - Root, Gravity * R)
    local High = math.atan2(v2 + Root, Gravity * R)
    if Low >= HARPOON_PITCH_MIN and Low <= HARPOON_PITCH_MAX then
        return Low
    end
    if High >= HARPOON_PITCH_MIN and High <= HARPOON_PITCH_MAX then
        return High
    end
    return math.clamp(Low, HARPOON_PITCH_MIN, HARPOON_PITCH_MAX)
end
function HarpoonMuzzle(Harpoon, HarpoonSeat)
    local Tube = HarpoonSeat and HarpoonSeat:FindFirstChild("TubeWeld")
    local Tip = Tube and Tube.Part1
    if Tip and Tip:IsA("BasePart") then
        return Tip
    end
    if not Harpoon then
        return HarpoonSeat
    end
    return Harpoon:FindFirstChild("Muzzle")
        or Harpoon:FindFirstChild("Tip")
        or Harpoon.PrimaryPart
        or HarpoonSeat
end
function HarpoonCooling(Harpoon)
    return Harpoon ~= nil and Harpoon:FindFirstChild("Cooldown") ~= nil
end
function HarpoonHeart()
    local boat = GetOwnBoat()
    if not boat then
        return false
    end
    local DriverSeat = boat:FindFirstChild("VehicleSeat")
    if not DriverSeat then
        return false
    end
    local Map = workspace:FindFirstChild("Map")
    local Heart = Map and Map:FindFirstChild("FrozenHeart")
    local HeartPos = GetHeartPos(Heart)
    if not HeartPos then
        SetStatus("Enganche fallido: no hay corazón")
        return false
    end
    local HeartStartY = HeartPos.Y
    if IsFrozenHeartHarpooned() then
        SetStatus("Corazón enganchado (Y=" .. string.format("%.0f", HeartPos.Y) .. ")")
        return true
    end
    local Harpoon = boat:FindFirstChild("Harpoon")
    local HarpoonSeat = Harpoon and Harpoon:FindFirstChild("Seat")
    if not HarpoonSeat then
        SetStatus("Enganche fallido: el barco no tiene asiento de arpón")
        return false
    end
    local BoatStartY = DriverSeat.Position.Y
    local function AimYaw(flat)
        return math.atan2(flat.X, flat.Z) + math.pi
    end
    local function ReadHeartPos()
        local HeartNow = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("FrozenHeart")
        return HeartNow and GetHeartPos(HeartNow) or nil
    end
    local function BowError(HeartPosNow)
        if not DriverSeat or not DriverSeat.Parent or not HeartPosNow then
            return nil
        end
        local pos = DriverSeat.Position
        local aim = Vector3.new(HeartPosNow.X - pos.X, 0, HeartPosNow.Z - pos.Z)
        if aim.Magnitude < 1 then
            return nil
        end
        local look = DriverSeat.CFrame.LookVector
        local dot = math.clamp(look.X * aim.Unit.X + look.Z * aim.Unit.Z, -1, 1)
        return math.acos(dot)
    end
    local function ParkShotPose()
        local HeartPosNow = ReadHeartPos()
        if not DriverSeat or not DriverSeat.Parent or not HeartPosNow then
            return false
        end
        local Target = Vector3.new(HeartPosNow.X + 300, BoatStartY, HeartPosNow.Z)
        local flat = Vector3.new(HeartPosNow.X - Target.X, 0, HeartPosNow.Z - Target.Z)
        if flat.Magnitude < 1 then
            return false
        end
        return pcall(function()
            DriverSeat.Throttle, DriverSeat.ThrottleFloat = 0, 0
            DriverSeat.Steer, DriverSeat.SteerFloat = 0, 0
            DriverSeat.CFrame = CFrame.new(Target) * CFrame.Angles(0, AimYaw(flat), 0)
            DriverSeat.AssemblyLinearVelocity = Vector3.zero
            DriverSeat.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    local CommF2 = Leviathan_CommF()
    local Fires = 0
    local Rounds = 0
    while _G.AutoLeviathanFull and Fires < 10 and Rounds < 14 do
        Rounds = Rounds + 1
        local Map2 = workspace:FindFirstChild("Map")
        local CurrentHeart = Map2 and Map2:FindFirstChild("FrozenHeart")
        local CurrentHeartPos = GetHeartPos(CurrentHeart)
        if not CurrentHeart or not CurrentHeartPos then
            break
        end
        if HeartHookDetected(HeartStartY) then
            SetStatus("Corazón enganchado (Y=" .. string.format("%.0f", CurrentHeartPos.Y) .. ")")
            break
        end
        SetStatus("Enganche: subo al timón (intento " .. Rounds .. ")")
        if not BoardSeatRetry(DriverSeat) then
            break
        end
        local ShotPoint = Vector3.new(CurrentHeartPos.X + 300, BoatStartY, CurrentHeartPos.Z)
        local pos0 = DriverSeat.Position
        local NeedStaging = true
        if (Vector3.new(pos0.X - ShotPoint.X, 0, pos0.Z - ShotPoint.Z)).Magnitude <= 40 then
            local Err0 = BowError(CurrentHeartPos)
            NeedStaging = (Err0 ~= nil and Err0 > math.rad(3))
        end
        local Stages = NeedStaging and { 600, 300 } or { 300 }
        SetStatus("Enganche: navego a X+300 del corazón (intento " .. Rounds .. ")")
        for _, OffsetX in ipairs(Stages) do
            local StageStart = os.clock()
            while _G.AutoLeviathanFull and os.clock() - StageStart < 45 do
                if not DriverSeat or not DriverSeat.Parent then
                    break
                end
                local HeartNow = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("FrozenHeart")
                local HeartPosNow = HeartNow and GetHeartPos(HeartNow)
                if not HeartPosNow then
                    break
                end
                local pos = DriverSeat.Position
                local TargetPoint = Vector3.new(HeartPosNow.X + OffsetX, BoatStartY, HeartPosNow.Z)
                local flat = Vector3.new(TargetPoint.X - pos.X, 0, TargetPoint.Z - pos.Z)
                local dist = flat.Magnitude
                SetStatus("Enganche: navegando a X+300 del corazón (dist " .. math.floor(dist) .. ")")
                if dist < 15 then
                    break
                end
                SailBoatTurn(DriverSeat, TargetPoint, _G.BoatSpeed, BoatStartY)
                if not IsSittingOn(DriverSeat) then
                    break
                end
            end
        end
        if not IsSittingOn(DriverSeat) then
            SetStatus("Enganche: no estoy en el timón, salto esta ronda")
            break
        end
        SetStatus("Enganche: apunto la proa al corazón (intento " .. Rounds .. ")")
        local AdjustStart = os.clock()
        local Aligned = false
        while _G.AutoLeviathanFull and os.clock() - AdjustStart < 15 do
            if not DriverSeat or not DriverSeat.Parent then
                break
            end
            if not IsSittingOn(DriverSeat) then
                SetStatus("Enganche: me caí del asiento, dejo de girar")
                break
            end
            local HeartPosNow = ReadHeartPos()
            if not HeartPosNow then
                break
            end
            local pos = DriverSeat.Position
            local flat = Vector3.new(HeartPosNow.X - pos.X, 0, HeartPosNow.Z - pos.Z)
            if flat.Magnitude < 0.5 then
                break
            end
            DriverSeat.Throttle, DriverSeat.ThrottleFloat = 0, 0
            DriverSeat.Steer, DriverSeat.SteerFloat = 0, 0
            DriverSeat.CFrame = CFrame.new(pos.X, BoatStartY, pos.Z) * CFrame.Angles(0, AimYaw(flat), 0)
            task.wait()
            local ErrNow = BowError(HeartPosNow)
            if ErrNow == nil or ErrNow <= math.rad(1.5) then
                task.wait()
                local ErrStable = BowError(HeartPosNow)
                if ErrStable == nil or ErrStable <= math.rad(2) then
                    Aligned = true
                    break
                end
            end
        end
        if not Aligned then
            SetStatus("Enganche: la proa no apunta al corazón, no disparo esta ronda")
            Unseat()
            break
        end
        SetStatus("Enganche: bajo al asiento del arpón (intento " .. Rounds .. ")")
        if not Unseat() then
            SetStatus("Enganche fallido: no pude bajarme, salto la ronda")
            break
        end
        task.wait(0.3)
        if not BoardSeatRetry(HarpoonSeat) then
            SetStatus("Enganche fallido: no pude subir al asiento del arpón")
            break
        end
        local YKeepStart = os.clock()
        while _G.AutoLeviathanFull and os.clock() - YKeepStart < 3 do
            ParkShotPose()
            task.wait(0.2)
        end
        local FireRejected = false
        if CommF2 then
            local CdStart = os.clock()
            while _G.AutoLeviathanFull and HarpoonCooling(Harpoon) and os.clock() - CdStart < 10 do
                SetStatus("Enganche: espero la recarga del arpón (intento " .. Rounds .. ")")
                ParkShotPose()
                task.wait(0.2)
            end
            ParkShotPose()
            task.wait()
            local ErrFire = BowError(ReadHeartPos())
            if ErrFire ~= nil and ErrFire > math.rad(3) then
                SetStatus("Enganche: la proa se movió, vuelvo a alinearla")
                local ReAligned = false
                if Unseat() then
                    task.wait(0.2)
                    if BoardSeatRetry(DriverSeat) then
                        local ReStart = os.clock()
                        while _G.AutoLeviathanFull and os.clock() - ReStart < 10 do
                            ParkShotPose()
                            task.wait()
                            local ErrRe = BowError(ReadHeartPos())
                            if ErrRe == nil or ErrRe <= math.rad(1.5) then
                                ReAligned = true
                                break
                            end
                        end
                    end
                    if ReAligned then
                        Unseat()
                        task.wait(0.2)
                        ReAligned = BoardSeatRetry(HarpoonSeat)
                        if ReAligned then
                            ParkShotPose()
                            task.wait(0.2)
                        end
                    end
                end
                if not ReAligned then
                    SetStatus("Enganche: la proa no apunta al corazón, no disparo esta ronda")
                    Unseat()
                    break
                end
            end
            local FireOrigin = HarpoonMuzzle(Harpoon, HarpoonSeat)
            local HeartPosFire = ReadHeartPos()
            local Pitch = HARPOON_PITCH_MAX
            if FireOrigin and HeartPosFire then
                Pitch = HarpoonSolvePitch(FireOrigin.Position, HeartPosFire)
            end
            SetStatus("Enganche: disparo el arpón nº " .. Rounds .. " (ángulo " .. string.format("%.1f", math.deg(Pitch)) .. "°)")
            local FireDone, FireResult = false, nil
            task.spawn(function()
                local ok, res = pcall(function()
                    return CommF2:InvokeServer("FireHarpoon", Pitch, HARPOON_YAW, Harpoon, workspace:GetServerTimeNow())
                end)
                FireResult = (ok and res) or false
                FireDone = true
            end)
            local FireWait = os.clock()
            while not FireDone and _G.AutoLeviathanFull and os.clock() - FireWait < 5 do
                task.wait(0.1)
            end
            if not FireDone then
                SetStatus("Enganche: el servidor no respondió al disparo, reintento")
            elseif not FireResult then
                FireRejected = true
                SetStatus("Enganche: el servidor rechazó el disparo (¿recarga?), reintento")
            end
        end
        Fires = Fires + 1
        local GrabbedNow = false
        if FireRejected then
            task.wait(0.5)
        else
            local PostWaitStart = os.clock()
            while _G.AutoLeviathanFull and os.clock() - PostWaitStart < 10 do
                if DriverSeat and DriverSeat.Parent then
                    local pos2 = DriverSeat.Position
                    if math.abs(pos2.Y - BoatStartY) > 5 then
                        DriverSeat.CFrame = CFrame.new(pos2.X, BoatStartY, pos2.Z) * (DriverSeat.CFrame - DriverSeat.CFrame.Position)
                    end
                end
                local Map3 = workspace:FindFirstChild("Map")
                local Heart3 = Map3 and Map3:FindFirstChild("FrozenHeart")
                local HeartPos3 = Heart3 and GetHeartPos(Heart3)
                if not Heart3 or not HeartPos3 then
                    SetStatus("Enganche: el corazón desapareció")
                    break
                end
                if HeartHookDetected(HeartStartY) then
                    SetStatus("Corazón enganchado (Y=" .. string.format("%.0f", HeartPos3.Y) .. ")")
                    GrabbedNow = true
                    break
                end
                SetStatus("Enganche: espero el resultado (disparo " .. Fires .. ", esperando " .. math.floor(os.clock() - PostWaitStart) .. " s)")
                task.wait(0.5)
            end
        end
        if GrabbedNow then
            break
        end
        SetStatus("Enganche fallido: bajo del arpón para reintentar")
        if not Unseat() then
            SetStatus("No pude bajar del arpón: intento la siguiente ronda")
        end
        task.wait(0.3)
    end
    Unseat()
    local MapFinal = workspace:FindFirstChild("Map")
    local HeartFinal = MapFinal and MapFinal:FindFirstChild("FrozenHeart")
    local HeartPosFinal = HeartFinal and GetHeartPos(HeartFinal)
    if HeartPosFinal and HeartHookDetected(HeartStartY) then
        SetStatus("¡Corazón enganchado!")
        return true
    end
    SetStatus("Fallo: el corazón no quedó enganchado")
    return false
end
local function RestorePlayerState()
    ClearHover()
    pcall(function()
        if RestoreWallClip then
            RestoreWallClip()
        end
    end)
end
function OpenLeviathanGate()
    local Map = workspace:FindFirstChild("Map")
    local Gate = Map and Map:FindFirstChild("LeviathanGate")
    local Watcher = Gate and Gate:FindFirstChild("FrozenWatcherPart")
    if not Watcher then
        return false
    end
    local WatcherPos = TargetPos(Watcher)
    if not WatcherPos then
        return false
    end
    _tp(LiveGateCF(5), function()
        return (not _G.AutoLeviathanFull) or SeaAPI.Leviathan_SegmentsExist()
    end)
    RestorePlayerState()
    SetStatus("En la puerta del Leviathan: esperando a que aparezca")
    local ArriveStart = os.clock()
    while _G.AutoLeviathanFull and os.clock() - ArriveStart < 60 do
        if SeaAPI.Leviathan_SegmentsExist() then
            SetStatus("Leviathan apareció: empiezo el combate")
            return true
        end
        local _, hrpA = GetCharacterParts()
        if hrpA and (hrpA.Position - WatcherPos).Magnitude < 150 then
            break
        end
        task.wait(0.5)
    end
    local CommF2 = Leviathan_CommF()
    local start = os.clock()
    local Fires = 0
    local LastInvoke = 0
    while _G.AutoLeviathanFull and os.clock() - start < 300 do
        if SeaAPI.Leviathan_SegmentsExist() then
            SetStatus("Leviathan apareció: empiezo el combate")
            return true
        end
        if CommF2 and os.clock() - LastInvoke >= 10 then
            LastInvoke = os.clock()
            Fires = Fires + 1
            SetStatus("Abriendo la puerta del Leviathan (intento " .. Fires .. ", cada 10 s)")
            pcall(function()
                CommF2:InvokeServer("OpenLeviathanGate")
            end)
        end
        task.wait(1)
    end
    return SeaAPI.Leviathan_SegmentsExist()
end
TikiWaypointCF = CFrame.new(-2044.52, 27.82, -701.59)
local TikiReturnCF = CFrame.new(-16206.9014, 7.75799561, 404.552002)
local HydraReturnRoute = {
    Vector3.new(7415.8325, 24.000849, -6664.6826),
    Vector3.new(1162.8353, 24.000189, -1825.8121),
    Vector3.new(2517.8875, 24.000118, 5109.431),
    Vector3.new(5172.726, 23.999813, 3893.6245),
    Vector3.new(5203.809, 24.00104, 2013.0905),
}
function ComputeSteerAngle(seat, targetPos)
    local cframe = seat.CFrame
    local look = (cframe.LookVector * Vector3.new(1, 0, 1)).Unit
    local toTarget = ((targetPos - cframe.Position) * Vector3.new(1, 0, 1)).Unit
    local angle = math.deg(math.acos(math.clamp(look:Dot(toTarget), -1, 1)))
    if look:Cross(toTarget).Y < 0 then angle = -angle end
    return angle
end
function TurnBoatTowards(seat, targetPos)
    local pos = seat.Position
    seat.CFrame = CFrame.lookAt(pos, Vector3.new(targetPos.X, pos.Y, targetPos.Z))
end
function TurnBoatPrimTowards(prim, targetPos)
    local pos = prim.Position
    prim.CFrame = CFrame.lookAt(pos, Vector3.new(targetPos.X, pos.Y, targetPos.Z))
end
local function SailToCF(seat, TargetCF, Speed, HeartCheck)
    Speed = Speed or _G.BoatSpeed or 180
    local TargetPos = TargetCF.Position
    local boat = (seat and seat.Parent and seat.Parent:IsA("Model")) and seat.Parent or nil
    local prim = boat and boat.PrimaryPart or nil
    if prim == seat then
        prim = nil
    end
    local Gyro = seat:FindFirstChildOfClass("BodyGyro")
    local OrigGyroTorque = Gyro and Gyro.MaxTorque
    local OrigMaxSpeed = seat.MaxSpeed
    local function SetThrottle(value)
        pcall(function()
            seat.Throttle = value
            seat.ThrottleFloat = value
        end)
        if prim then
            pcall(function()
                prim.ThrottleFloat = value
                prim.Throttle = value
            end)
        end
    end
    local start = os.clock()
    local LastCheckPos = seat.Position
    local LastCheckAt = os.clock()
    local LastHeartCheckAt = 0
    local Arrived = false
    local SailStalls = 0
    local NearStillSince = nil
    local LastFrame = os.clock()
    while _G.AutoLeviathanFull and os.clock() - start < 900 do
        local now = os.clock()
        local dt = math.clamp(now - LastFrame, 0, 0.1)
        LastFrame = now
        if NavigationOwner then
            SetThrottle(0)
            break
        end
        LastSailAt = now
        if not seat or not seat.Parent or not IsSittingOn(seat) then
            break
        end
        if HeartCheck and now - LastHeartCheckAt >= 1 then
            LastHeartCheckAt = now
            if not HeartCheck(seat) then
                break
            end
        end
        if now - LastCheckAt >= 30 then
            local Moved = (seat.Position - LastCheckPos).Magnitude
            if Moved < 200 then
                SailStalls = SailStalls + 1
                if SailStalls >= 2 then
                    SailStalls = 0
                    LastCheckPos = seat.Position
                    LastCheckAt = os.clock()
                    if _G.RJR_RecoverLock then
                        _G.RJR_RecoverLock("el barco no avanza volviendo a Tiki")
                    end
                    break
                end
                SetStatus("Menos de 200 en 30 s: bajo y vuelvo a subir para reiniciar")
                if not Unseat() then
                    SetStatus("Atascado y no pude bajarme: sigo esperando")
                    LastCheckPos = seat.Position
                    LastCheckAt = os.clock()
                else
                    task.wait(0.5)
                    if not BoardSeatRetry(seat) then
                        break
                    end
                    LastCheckPos = seat.Position
                    LastCheckAt = os.clock()
                end
            else
                SailStalls = 0
                LastCheckPos = seat.Position
                LastCheckAt = os.clock()
            end
        end
        local pos = seat.Position
        local flat = Vector3.new(TargetPos.X - pos.X, 0, TargetPos.Z - pos.Z)
        local distance = flat.Magnitude
        SetStatus("Volviendo a Tiki (dist " .. math.floor(distance) .. ", navegando " .. math.floor(now - start) .. " s)")
        if distance <= 40 then
            Arrived = true
            break
        end
        if distance <= 150 then
            local horiz = (seat.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
            if horiz < 5 then
                NearStillSince = NearStillSince or now
                if now - NearStillSince >= 1.5 then
                    Arrived = true
                    break
                end
            else
                NearStillSince = nil
            end
        else
            NearStillSince = nil
        end
        if Gyro and Gyro.Parent and Gyro.MaxTorque.Magnitude > 0 then
            pcall(function()
                Gyro.MaxTorque = Vector3.zero
            end)
        end
        local steerAngle = ComputeSteerAngle(seat, TargetPos)
        local stepDeg = math.clamp(steerAngle, -120 * dt, 120 * dt)
        pcall(function()
            seat.MaxSpeed = Speed
            local look = seat.CFrame.LookVector * Vector3.new(1, 0, 1)
            local cur = math.atan2(-look.X, -look.Z)
            seat.CFrame = CFrame.new(seat.Position) * CFrame.Angles(0, cur + math.rad(stepDeg), 0)
        end)
        SetThrottle(1)
        RunService.Heartbeat:Wait()
    end
    SetThrottle(0)
    pcall(function()
        seat.MaxSpeed = OrigMaxSpeed
    end)
    if Gyro and Gyro.Parent and OrigGyroTorque then
        pcall(function()
            Gyro.MaxTorque = OrigGyroTorque
        end)
    end
    return Arrived
end
function ReturnTiki(Speed)
    Speed = Speed or _G.BoatSpeed or 180
    local boat = GetOwnBoat()
    if not boat then
        print("[ReturnTiki] sin barco")
        return false
    end
    local DriverSeat = boat:FindFirstChild("VehicleSeat")
    if not DriverSeat then
        print("[ReturnTiki] sin asiento de conductor")
        return false
    end
    if not BoardSeatRetry(DriverSeat) then
        print("[ReturnTiki] no pude subir al timón")
        return false
    end
    if _G.LeviathanDestination == "Hydra" then
        SetStatus("Navegando la ruta fija a Hydra")
        for _, point in ipairs(HydraReturnRoute) do
            if not SailToCF(DriverSeat, CFrame.new(point), Speed) then
                return false
            end
        end
        SetStatus("Llegué al destino Hydra")
        return true
    end
    print("[ReturnTiki] ya estoy en el timón")
    SetStatus("Volviendo a Tiki")
    local function HeartCloseCheck(seat)
        local Map = workspace:FindFirstChild("Map")
        local Heart = Map and Map:FindFirstChild("FrozenHeart")
        local HeartPos = Heart and GetHeartPos(Heart)
        if not HeartPos then
            SetStatus("Volviendo a Tiki: el corazón desapareció, cancelo")
            print("[ReturnTiki] heart gone, interrupt leg")
            return false
        end
        local Dist = (HeartPos - seat.Position).Magnitude
        if Dist > 3000 then
            SetStatus("Volviendo a Tiki: corazón a " .. math.floor(Dist) .. " del barco, cancelo")
            print("[ReturnTiki] heart check fail dist=" .. math.floor(Dist))
            return false
        end
        return true
    end
    local TotalStart = os.clock()
    local Returned = false
    while _G.AutoLeviathanFull and os.clock() - TotalStart < 1800 do
        local Map = workspace:FindFirstChild("Map")
        local Heart = Map and Map:FindFirstChild("FrozenHeart")
        if not Heart then
            SetStatus("El corazón desapareció: dejo de volver a Tiki")
            print("[ReturnTiki] heart gone, stop return")
            break
        end
        local HeartPos = Heart and GetHeartPos(Heart)
        if not HeartPos then
            SetStatus("El corazón desapareció: dejo de volver a Tiki")
            print("[ReturnTiki] heart gone, stop return")
            break
        end
        if not DriverSeat or not DriverSeat.Parent or not IsSittingOn(DriverSeat) then
            print("[ReturnTiki] me caí del asiento: vuelvo al timón")
            local b2 = GetOwnBoat()
            if not b2 then
                break
            end
            DriverSeat = b2:FindFirstChild("VehicleSeat")
            if not DriverSeat or not BoardSeatRetry(DriverSeat) then
                break
            end
        end
        local WentToHeart = false
        local BoatPos = DriverSeat.Position
        local Dist3D = (HeartPos - BoatPos).Magnitude
        if Dist3D > 3000 then
            SetStatus("Volviendo a Tiki: corazón a " .. math.floor(Dist3D) .. " — voy justo debajo del corazón")
            print("[ReturnTiki] heart far=" .. math.floor(Dist3D) .. ", sail to heart")
            SailToCF(DriverSeat, CFrame.new(HeartPos.X, BoatPos.Y, HeartPos.Z), Speed)
            SetStatus("Debajo del corazón: espero 1.5 s")
            local HoldStart = os.clock()
            while _G.AutoLeviathanFull and os.clock() - HoldStart < 1.5 do
                task.wait(0.2)
            end
            WentToHeart = true
        end
        if not WentToHeart then
            print("[ReturnTiki] empieza el primer tramo")
            local R1 = SailToCF(DriverSeat, TikiWaypointCF, Speed, HeartCloseCheck)
            print("[ReturnTiki] primer tramo terminado arrived=" .. tostring(R1))
            if R1 then
                local R2 = SailToCF(DriverSeat, TikiReturnCF, Speed, HeartCloseCheck)
                pcall(function()
                    DriverSeat.CFrame = TikiReturnCF
                end)
                print("[ReturnTiki] segundo tramo terminado arrived=" .. tostring(R2))
                if R2 then
                    Returned = true
                    break
                end
            end
        end
        task.wait(0.2)
    end
    if Returned and _G.LeviathanDestination == "Tiki" and _G.ReturnMode ~= "Home" then
        SetStatus("De vuelta en Tiki: espero a que el corazón desaparezca")
    end
    return Returned
end
local function WaitForTeammates(boat, DriverSeat, ShouldStop, FightEvents, NoRebuy, MaxWait, FarImmediate)
    if FightEvents == nil then
        FightEvents = true
    end
    local FarStart = nil
    local WaitStart = os.clock()
    local LastHopOffAt = os.clock()
    local LastCrewCount = -1
    while _G.AutoLeviathanFull and _G.Mode == "Capitán" do
        if EnchantHandoff.Park("captain") then continue end
        if _G.SoloSeaFarm then return boat, DriverSeat, false end
        if MaxWait and os.clock() - WaitStart >= MaxWait then
            SetStatus("Se agotó la espera de compañeros")
            return boat, DriverSeat, false
        end
        if ShouldStop and ShouldStop() then
            return boat, DriverSeat, true
        end
        if not IsSittingOn(DriverSeat) then
            SetStatus("Esperando compañeros: el capitán sube al timón primero")
            if not BoardSeatRetry(DriverSeat) then
                local b2 = GetOwnBoat()
                if not b2 then
                    SetStatus("El barco desapareció: vuelvo a comprarlo")
                    return boat, DriverSeat, false
                end
                local s2 = b2:FindFirstChild("VehicleSeat")
                if not s2 then
                    SetStatus("El barco nuevo no tiene timón: vuelvo a comprar")
                    return boat, DriverSeat, false
                end
                boat, DriverSeat = b2, s2
            end
        end
        if not boat or not boat.Parent then
            SetStatus("El barco desapareció mientras esperaba: vuelvo a comprar")
            return boat, DriverSeat, false
        end
        if CountTeammatesOnBoat(boat) >= 4 then
            return boat, DriverSeat, false
        end
        if not NoRebuy then
            local ND = NearestPlayerDistance(boat)
            local RebuyCd = os.clock() - LastRebuyAt
            if FarImmediate then
                if ND > 10000 then
                    if RebuyCd >= 60 then
                        SetStatus("El compañero más cercano está a más de 10000: vuelvo a comprar barco")
                        local b3, s3 = RebuyBoatAndBoard()
                        if b3 and s3 then
                            boat, DriverSeat = b3, s3
                        end
                    else
                        SetStatus("Compañero lejos, recompra en espera: aguardo (" .. math.floor(60 - RebuyCd) .. " s)")
                    end
                end
            elseif ND > 12000 then
                if RebuyCd < 60 then
                    FarStart = nil
                else
                    FarStart = FarStart or os.clock()
                    if os.clock() - FarStart >= 30 then
                        FarStart = nil
                        SetStatus("Compañeros demasiado lejos: vuelvo al muelle a comprar")
                        local b3, s3 = RebuyBoatAndBoard()
                        if b3 and s3 then
                            boat, DriverSeat = b3, s3
                        end
                    end
                end
            else
                FarStart = nil
            end
        else
            FarStart = nil
        end
        local Mob, Root, Skill = SeaAPI.Sea_Mob()
        if FightEvents and Mob and Root then
            SetStatus("Mientras espero, farmeo: " .. Mob.Name)
            if not Unseat() then
                SetStatus("No pude bajarme: sigo intentando pelear")
            end
            local Stuck = {}
            while _G.AutoLeviathanFull do
                if ShouldStop and ShouldStop() then
                    break
                end
                if CountTeammatesOnBoat(boat) >= 4 then
                    break
                end
                local M, R, S = SeaAPI.Sea_Mob(SeaAPI.SearchRange, Stuck)
                if not M or not R then
                    break
                end
                SeaAPI.FightSeaEvent(M, R, S)
                if SeaAPI.Sea_MobStillAlive(M) then
                    Stuck[M] = true
                end
                task.wait(0.5)
            end
            if DriverSeat and DriverSeat.Parent then
                BoardSeatRetry(DriverSeat)
            end
        else
            local CrewNow = CountTeammatesOnBoat(boat)
            if CrewNow ~= LastCrewCount then
                LastCrewCount = CrewNow
                LastHopOffAt = os.clock()
            end
            if os.clock() - LastHopOffAt >= 30 then
                LastHopOffAt = os.clock()
                SetStatus("Esperando compañeros: bajo del asiento y vuelvo a subir (anti-atasco)")
                if Unseat() then
                    task.wait(0.4)
                    if DriverSeat and DriverSeat.Parent then
                        BoardSeatRetry(DriverSeat, 5, 2)
                    end
                end
            end
            SetStatus("Esperando compañeros a bordo (" .. tostring(CrewNow) .. "/4)")
            task.wait(1)
        end
    end
    return boat, DriverSeat, false
end
local function SoloFarmSeaMob(MaxDistance, Exclude)
    return SeaAPI.Sea_Mob(MaxDistance, Exclude)
end
local function CaptainFarmPhase()
    local boat = GetOwnBoat()
    if not boat then
        BuyOwnBoat()
        local SpawnStart = os.clock()
        while _G.AutoLeviathanFull and not _G.RJR_Resetting and os.clock() - SpawnStart < 20 do
            boat = GetOwnBoat()
            if boat then
                break
            end
            task.wait(0.5)
        end
    end
    if not boat then
        return
    end
    local DriverSeat = boat:FindFirstChild("VehicleSeat")
    if not DriverSeat then
        return
    end
    if not BoardSeatRetry(DriverSeat) then
        SetStatus("No pude subir al timón: vuelvo al bucle principal")
        return
    end
    if _G.SoloSeaFarm then
        SetStatus("Farmeo en solitario: no espero compañeros")
    else
        SetStatus("Esperando a 4 compañeros a bordo")
        boat, DriverSeat = WaitForTeammates(boat, DriverSeat, nil, true, false, nil, true)
        if CountTeammatesOnBoat(boat) >= 4 then
            SetStatus("4 compañeros a bordo: navego en 0.5 s")
            task.wait(0.5)
            SetStatus("4 compañeros a bordo: listos para farmear")
        end
    end
    local FarmDone = false
    local FarmStart = os.clock()
    if not _G.SoloSeaFarm then
        task.spawn(function()
            while _G.AutoLeviathanFull and not FarmDone do
                task.wait(2)
                if _G.SoloSeaFarm then break end
                local S = GetBribeStatus()
                if S == nil or S ~= -1 then
                    FarmDone = true
                end
            end
        end)
    end
    local LastTeamCheck = 0
    local LastMobCheck = 0
    local LastSlowCheck = 0
    local Fought = {}
    local Mob, Root, Skill = nil, nil, false
    while _G.AutoLeviathanFull and _G.Mode == "Capitán" and not FarmDone do
        if EnchantHandoff.Park("captain") then continue end
        if os.clock() - LastSlowCheck >= 0.4 then
            LastSlowCheck = os.clock()
            local MapX = workspace:FindFirstChild("Map")
            if not _G.SoloSeaFarm and (SeaAPI.Leviathan_SegmentsExist() or (MapX and MapX:FindFirstChild("LeviathanGate"))) then
                SetStatus("Leviathan apareció: dejo el farmeo y voy a cazarlo")
                break
            end
            local b2 = GetOwnBoat()
            local s2 = b2 and b2:FindFirstChild("VehicleSeat")
            if b2 and s2 then
                boat = b2
                DriverSeat = s2
            elseif _G.AutoLeviathanFull then
                local _, _, humR = GetCharacterParts()
                if humR and humR.Health > 0 then
                    local b3, s3 = RebuyBoatAndBoard()
                    if b3 and s3 then
                        boat, DriverSeat = b3, s3
                    end
                end
            end
        end
        if os.clock() - LastTeamCheck >= 1 then
            LastTeamCheck = os.clock()
            if not _G.SoloSeaFarm and CountTeammatesOnBoat(boat) < 4 then
                local b3, s3, Stopped = WaitForTeammates(boat, DriverSeat, function()
                    return FarmDone
                end, true, false, nil, true)
                boat, DriverSeat = b3, s3
                if Stopped then
                    break
                end
                task.wait(0.5)
            else
                local b2 = GetOwnBoat()
                local s2 = b2 and b2:FindFirstChild("VehicleSeat")
                if b2 and s2 then
                    boat, DriverSeat = b2, s2
                end
            end
        end
        if os.clock() - LastMobCheck >= 0.2 then
            LastMobCheck = os.clock()
            Mob, Root, Skill = SoloFarmSeaMob(SeaAPI.SearchRange, Fought)
        end
        if Mob and Root then
            SetStatus("Farmeo marino: peleando a pie")
            if not Unseat() then
                SetStatus("No pude bajarme: sigo intentando pelear")
            end
            while _G.AutoLeviathanFull and not FarmDone do
                local M, R, S = SoloFarmSeaMob(SeaAPI.SearchRange, Fought)
                if not M or not R then
                    break
                end
                SeaAPI.FightSeaEvent(M, R, S)
                if SeaAPI.Sea_MobStillAlive(M) then
                    Fought[M] = true
                end
                task.wait(0.5)
            end
            if DriverSeat and DriverSeat.Parent then
                BoardSeatRetry(DriverSeat)
            end
            LastTeamCheck = 0
            LastMobCheck = 0
        else
            if not DriverSeat or not DriverSeat.Parent then
                task.wait(0.2)
            elseif not IsSittingOn(DriverSeat) then
                BoardSeat(DriverSeat, 3)
                task.wait()
            else
                SetStatus("Farmeo marino: patrullando (llevo " .. math.floor(os.clock() - FarmStart) .. " s)")
                local staying = SailBoatStream(DriverSeat, _G.BoatSpeed)
                if staying == false then
                    local b3, s3 = RebuyBoatAndBoard()
                    if b3 and s3 then
                        boat, DriverSeat = b3, s3
                    end
                end
            end
        end
    end
end
local function RunNav(fn)
    return pcall(fn)
end
local function IsAtTikiSpawn()
    local _, hrp = GetCharacterParts()
    if not hrp then return false end
    local delta = hrp.Position - TikiReturnCF.Position
    return Vector3.new(delta.X, 0, delta.Z).Magnitude <= 2500
end
local function PressHomeButton()
    local net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
    local remote = net and net:FindFirstChild("RE/OnAnalyticsActivity")
    local remotes = RS:FindFirstChild("Remotes")
    local commF = remotes and remotes:FindFirstChild("CommF_")
    if not remote or not commF then
        SetStatus("Remotes del botón Home no disponibles: la navegación sigue detenida")
        NavigationOwner = "home-return"
        return false
    end
    NavigationOwner = "home-return"
    ClearHover()
    if CurrentTween then pcall(function() CurrentTween:Cancel() end); CurrentTween = nil end
    local _, hrp = GetCharacterParts()
    if hrp then
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    local homeOk = pcall(function() remote:FireServer("HUD/Button/Home") end)
    if not homeOk then
        SetStatus("Falló el evento del botón Home: la navegación sigue detenida")
        return false
    end
    local teleportOk = pcall(function() commF:InvokeServer("TeleportToSpawn") end)
    if not teleportOk then
        SetStatus("Falló TeleportToSpawn: la navegación sigue detenida")
        return false
    end
    SetStatus("Botón Home y TeleportToSpawn enviados: confirmando llegada a Tiki")
    local started = os.clock()
    while _G.AutoLeviathanFull and os.clock() - started < 20 do
        if IsAtTikiSpawn() then
            SetStatus("De vuelta en Tiki: navegación bloqueada")
            return true
        end
        task.wait(0.25)
    end
    SetStatus("TeleportToSpawn enviado, pero no se confirmó la llegada a Tiki: navegación bloqueada")
    return false
end
local function HeartFinishPhase()
    if _G.AutoLeviathanFull and not GetOwnBoat() then
        BuyOwnBoat("Corazón presente y sin barco: voy a comprar uno")
        local BoatWaitStart = os.clock()
        while _G.AutoLeviathanFull and not _G.RJR_Resetting and os.clock() - BoatWaitStart < 30 do
            if GetOwnBoat() then
                break
            end
            task.wait(0.5)
        end
    end
    local Grabbed = HarpoonHeart()
    if not Grabbed then
        return
    end
    SetStatus("Corazón enganchado: subo al barco en 2 s")
    local PreSyncStart = os.clock()
    while _G.AutoLeviathanFull and os.clock() - PreSyncStart < 2 do
        task.wait(0.25)
    end
    local Returned = false
    if _G.ReturnMode == "Home" then
        SetStatus("Corazón enganchado: me detengo y vuelvo a Tiki con el botón Home")
        PressHomeButton()
    else
        local boat = GetOwnBoat()
        local DriverSeat = boat and boat:FindFirstChild("VehicleSeat")
        if DriverSeat and not IsSittingOn(DriverSeat) then
            SetStatus("Corazón enganchado: subo al timón")
            BoardSeatRetry(DriverSeat)
        end
        SetStatus("En el timón: vuelvo en barco en 2 s")
        local PostBoardStart = os.clock()
        while _G.AutoLeviathanFull and os.clock() - PostBoardStart < 2 do
            task.wait(0.25)
        end
        Returned = ReturnTiki()
    end
    local HeartLockDone = false
    if Returned then
        task.spawn(function()
            while _G.AutoLeviathanFull and not HeartLockDone do
                pcall(function()
                    local bL = GetOwnBoat()
                    local sL = bL and bL:FindFirstChild("VehicleSeat")
                    if sL and IsSittingOn(sL) then
                        local _, hrpL = GetCharacterParts()
                        if hrpL then
                            hrpL.CFrame = CFrame.new(TikiReturnCF.Position.X, hrpL.Position.Y, TikiReturnCF.Position.Z) * (hrpL.CFrame - hrpL.CFrame.Position)
                        end
                        sL.ThrottleFloat = 1
                        sL.SteerFloat = 0
                    end
                end)
                task.wait(0.2)
            end
        end)
    end
    local WaitStart = os.clock()
    local LastHeartScan = 0
    while _G.AutoLeviathanFull and os.clock() - WaitStart < 1800 do
        local Map = workspace:FindFirstChild("Map")
        local Heart = Map and Map:FindFirstChild("FrozenHeart")
        local HeartGone = not Heart
        if Heart and Heart:IsA("BasePart") then
            HeartGone = Heart.Transparency >= 1
        elseif Heart then
            local primary = Heart:IsA("Model") and Heart.PrimaryPart
            local PrimaryGone = primary == nil or primary.Transparency >= 1
            if PrimaryGone and os.clock() - LastHeartScan >= 5 then
                LastHeartScan = os.clock()
                local AnyVisible = false
                for _, p in ipairs(Heart:GetDescendants()) do
                    if p:IsA("BasePart") and p.Transparency < 1 then
                        AnyVisible = true
                        break
                    end
                end
                HeartGone = not AnyVisible
            end
        end
        if HeartGone then
            HeartLockDone = true
            SetStatus("El corazón desapareció: voy al muelle a comprar barco")
            break
        end
        if not Returned and not Heart then
            HeartLockDone = true
            SetStatus("El barco desapareció: compro uno nuevo sin esperar el corazón")
            break
        end
        if _G.ReturnMode == "Home" and NavigationOwner == "home-return" then
            SetStatus(IsAtTikiSpawn()
                and "En Tiki: espero al corazón y a que vuelva el barco"
                or "Esperando volver a Tiki con el botón Home")
        else
            SetStatus("Esperando a que el corazón desaparezca (llevo " .. math.floor(os.clock() - WaitStart) .. " s)")
        end
        task.wait(2)
    end
    HeartLockDone = true
    if not _G.AutoLeviathanFull then
        if NavigationOwner == "home-return" then NavigationOwner = nil end
        return
    end
    if _G.ReturnMode == "Home" then
        SetStatus("Fase del corazón terminada: espero el barco en Tiki")
        local BoatBack = false
        local BoatWaitStart = os.clock()
        while _G.AutoLeviathanFull and os.clock() - BoatWaitStart < 180 do
            local bWait = GetOwnBoat()
            local sWait = bWait and bWait:FindFirstChild("VehicleSeat")
            if sWait and Vector3.new(
                sWait.Position.X - TikiReturnCF.Position.X,
                0,
                sWait.Position.Z - TikiReturnCF.Position.Z
            ).Magnitude <= 2500 then
                BoatBack = true
                SetStatus("El barco volvió a Tiki: sigo con el flujo principal")
                break
            end
            task.wait(2)
        end
        if NavigationOwner == "home-return" then NavigationOwner = nil end
        if not _G.AutoLeviathanFull then return end
        if BoatBack then return end
        SetStatus("El barco no volvió a Tiki a tiempo: compro otro y sigo")
    elseif not Unseat() then
        SetStatus("El corazón desapareció y no pude bajarme: voy igual a comprar")
    end
    local OldBoat = GetOwnBoat()
    BuyOwnBoat("Corazón desaparecido: voy al muelle a comprar barco")
    local SpawnStart = os.clock()
    while _G.AutoLeviathanFull and not _G.RJR_Resetting and os.clock() - SpawnStart < 20 do
        local b3 = GetOwnBoat()
        if b3 and b3 ~= OldBoat then
            break
        end
        task.wait(0.5)
    end
end
local HuntStart = nil
local function CaptainHuntPhase()
    if _G.SoloSeaFarm then return end
    if HuntStart == nil then
        HuntStart = os.clock()
    end
    local HuntSuccess = false
    local MapEarly = workspace:FindFirstChild("Map")
    if SeaAPI.Leviathan_SegmentsExist() or (MapEarly and MapEarly:FindFirstChild("LeviathanGate")) then
        HuntSuccess = true
    end
    local boat = nil
    local DriverSeat = nil
    if not HuntSuccess then
        boat = GetOwnBoat()
        if not boat then
            BuyOwnBoat()
            local SpawnStart = os.clock()
            while _G.AutoLeviathanFull and not _G.RJR_Resetting and os.clock() - SpawnStart < 20 do
                boat = GetOwnBoat()
                if boat then
                    break
                end
                task.wait(0.5)
            end
        end
        if not boat then
            return
        end
        DriverSeat = boat:FindFirstChild("VehicleSeat")
        if not DriverSeat then
            return
        end
        if not BoardSeatRetry(DriverSeat) then
            SetStatus("No pude subir al timón: vuelvo al bucle principal")
            return
        end
        NoClip(true)
    end
    local LastHuntCheck = 0
    local LastTeamCheck2 = 0
    local LastMobCheck = 0
    while _G.AutoLeviathanFull and _G.Mode == "Capitán" and not _G.SoloSeaFarm and not HuntSuccess do
        if EnchantHandoff.Park("captain") then continue end
        if not boat or not boat.Parent or _G.RJR_AbandonedBoats[boat] then
            SetStatus("El barco desapareció durante la caza: vuelvo al bucle principal")
            return
        end
        if not IsSittingOn(DriverSeat) then
            SetStatus("Me caí del asiento: vuelvo al timón")
            if not BoardSeatRetry(DriverSeat, 5, 2) then
                SetStatus("No pude volver al barco: vuelvo al bucle principal")
                return
            end
        end
        if os.clock() - LastHuntCheck >= 0.2 then
            LastHuntCheck = os.clock()
            local Map = workspace:FindFirstChild("Map")
            if SeaAPI.Leviathan_SegmentsExist() or (Map and Map:FindFirstChild("LeviathanGate")) then
                SetStatus("La puerta del Leviathan apareció: detengo el barco")
                HuntSuccess = true
                break
            end
            SetStatus("Buscando al Leviathan: navegando (llevo " .. math.floor(os.clock() - HuntStart) .. " s)")
        end
        if os.clock() - LastTeamCheck2 >= 1 then
            LastTeamCheck2 = os.clock()
            if not _G.SoloSeaFarm and CountTeammatesOnBoat(boat) < 4 then
                local b3, s3 = WaitForTeammates(boat, DriverSeat, nil, _G.HuntFightEvents)
                boat, DriverSeat = b3, s3
                if not boat or not DriverSeat or not boat.Parent then
                    SetStatus("El barco desapareció mientras esperaba: dejo la caza")
                    return
                end
                task.wait(0.5)
                SetStatus("Buscando al Leviathan: sigo navegando")
            end
        end
        if _G.HuntFightEvents and os.clock() - LastMobCheck >= 0.5 then
            LastMobCheck = os.clock()
            local Mob, Root, Skill = SeaAPI.Sea_Mob(SeaAPI.SearchRange)
            if Mob and Root then
                SetStatus("De caza: farmeo " .. Mob.Name)
                if not Unseat() then
                    SetStatus("No pude bajarme: sigo intentando pelear")
                end
                local Stuck = {}
                while _G.AutoLeviathanFull do
                    local MapX = workspace:FindFirstChild("Map")
                    if SeaAPI.Leviathan_SegmentsExist() or (MapX and MapX:FindFirstChild("LeviathanGate")) then
                        break
                    end
                    local M, R, S = SeaAPI.Sea_Mob(SeaAPI.SearchRange, Stuck)
                    if not M or not R then
                        break
                    end
                    SeaAPI.FightSeaEvent(M, R, S, function()
                        local MapX2 = workspace:FindFirstChild("Map")
                        return SeaAPI.Leviathan_SegmentsExist() or (MapX2 and MapX2:FindFirstChild("LeviathanGate"))
                    end)
                    if SeaAPI.Sea_MobStillAlive(M) then
                        Stuck[M] = true
                    end
                    task.wait(0.5)
                end
                if DriverSeat and DriverSeat.Parent then
                    BoardSeatRetry(DriverSeat)
                end
                LastTeamCheck2 = 0
            end
        end
        local staying = SailBoatStream(DriverSeat, _G.BoatSpeed)
        if staying == false then
            local b3, s3 = RebuyBoatAndBoard()
            if b3 and s3 then
                boat, DriverSeat = b3, s3
            end
        end
    end
    if not HuntSuccess then
        SetStatus("La caza terminó con error: reinicio")
        return
    end
    HuntStart = nil
    if not Unseat() then
        SetStatus("No pude bajarme: reintento")
        return
    end
    OpenLeviathanGate()
    local Killed = SeaAPI.FightLeviathan(nil, 8)
    if not Killed then
        SetStatus("Leviathan no derrotado: reinicio")
        return
    end
    SetStatus("Leviathan derrotado")
    if _G.AutoLeviathanFull and not GetOwnBoat() then
        BuyOwnBoat()
        local BoatWaitStart = os.clock()
        while _G.AutoLeviathanFull and not _G.RJR_Resetting and os.clock() - BoatWaitStart < 30 do
            if GetOwnBoat() then
                break
            end
            task.wait(0.5)
        end
    end
    local HeartStart = os.clock()
    while _G.AutoLeviathanFull and os.clock() - HeartStart < 900 do
        local Map = workspace:FindFirstChild("Map")
        if Map and Map:FindFirstChild("FrozenHeart") then
            SetStatus("El corazón apareció: engancho en 5 s")
            break
        end
        SetStatus("Esperando a que aparezca el corazón (llevo " .. math.floor(os.clock() - HeartStart) .. " s)")
        task.wait(1)
    end
    local PostHeartStart = os.clock()
    while _G.AutoLeviathanFull and os.clock() - PostHeartStart < 5 do
        SetStatus("El corazón apareció: engancho en 5 s (llevo " .. math.floor(os.clock() - PostHeartStart) .. " s)")
        task.wait(0.5)
    end
    HeartFinishPhase()
end
local CaptainRunning = false
local function StartCaptain()
    if CaptainRunning then
        return
    end
    CaptainRunning = true
    task.spawn(function()
        while _G.AutoLeviathanFull and _G.Mode == "Capitán" do
            if EnchantHandoff.Park("captain") then continue end
            StatusPrefix = ""
            local ok, err = pcall(function()
                local Map = workspace:FindFirstChild("Map")
                local Heart = Map and Map:FindFirstChild("FrozenHeart")
                if Heart and not _G.SoloSeaFarm then
                    SetStatus("Corazón detectado: continúo con el enganche")
                    HeartFinishPhase()
                    return
                end
                if not _G.SoloSeaFarm then
                    local S = GetBribeStatus()
                    if S == nil then
                        SetStatus("Esperando el estado del soborno (no disponible)")
                        task.wait(2)
                        return
                    end
                    if S ~= -1 and S ~= 5 then
                        SetStatus("Soborno incompleto (" .. tostring(S) .. "/5): soborno ahora")
                        BribeUntilDone()
                        S = GetBribeStatus()
                    end
                    if SeaAPI.Leviathan_SegmentsExist() or (Map and Map:FindFirstChild("LeviathanGate")) then
                        SetStatus("Leviathan detectado: voy a cazarlo")
                        RunNav(CaptainHuntPhase)
                        return
                    end
                    if S == 5 then
                        SetStatus("Soborno completado: empiezo la caza del Leviathan")
                        RunNav(CaptainHuntPhase)
                    else
                        SetStatus("Soborno incompleto: farmeo eventos mientras espero")
                        RunNav(CaptainFarmPhase)
                    end
                else
                    SetStatus("Farmeo en solitario: solo objetivos seleccionados")
                    RunNav(CaptainFarmPhase)
                end
            end)
            if not ok then
                task.wait(0.5)
            end
            task.wait(1)
        end
        CaptainRunning = false
    end)
end
local FollowerRunning = false
local LastLeviathanSeen = 0
local FollowSeatsFull = false
local function IsOnCaptainBoat(boat)
    local _, _, hum = GetCharacterParts()
    if not hum or not hum.SeatPart or not SeatAttached(hum) then
        return false
    end
    return hum.SeatPart:IsDescendantOf(boat)
end
local function IsCaptainOnBoat(boat)
    local captain = Players:FindFirstChild(_G.FollowTarget)
    local char = captain and captain.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local DriverSeat = boat and boat:FindFirstChild("VehicleSeat")
    return hum ~= nil and DriverSeat ~= nil and hum.SeatPart == DriverSeat
end
local function FollowerBoardSeat(boat)
    local cannons = GetCannons(boat)
    local _, hrp0 = GetCharacterParts()
    local firstSeat = boat and (boat:FindFirstChild("VehicleSeat") or cannons[1])
    if hrp0 and firstSeat and (hrp0.Position - firstSeat.Position).Magnitude > 2500 then
        if (hrp0.Position - firstSeat.Position).Magnitude > BoatFindRange then
            SetStatus("Siguiendo: el barco del capitán está a más de " .. BoatFindRange .. " — no lo persigo")
            return false
        end
        SetStatus("Siguiendo: el barco está lejos, me acerco volando")
        ClearHover()
        local FlyStart = os.clock()
        while _G.AutoLeviathanFull and os.clock() - FlyStart < 30 do
            local _, hrp1 = GetCharacterParts()
            if not hrp1 or not firstSeat or not firstSeat.Parent then
                break
            end
            if (hrp1.Position - firstSeat.Position).Magnitude <= 500 then
                break
            end
            _tp(function()
                return firstSeat.Parent and firstSeat.CFrame or nil
            end, function()
                local _, h = GetCharacterParts()
                return (not firstSeat.Parent) or (not h)
                    or (firstSeat.Position - h.Position).Magnitude <= 500
            end)
            task.wait(0.1)
        end
    end
    local SeatTrySeconds = math.floor(tonumber(_G.FollowerSeatTrySeconds) or 2)
    if SeatTrySeconds < 1 then
        SeatTrySeconds = 2
    end
    local tried = {}
    local BoardStart = os.clock()
    local BoardBudget = math.clamp(#cannons * SeatTrySeconds + 10, 20, 45)
    while _G.AutoLeviathanFull and os.clock() - BoardStart < BoardBudget do
        local seat, FreeSeats = nil, 0
        for _, cannon in ipairs(cannons) do
            local s = cannon:FindFirstChild("Seat")
            if s and not IsSeatOccupied(s) then
                FreeSeats = FreeSeats + 1
                if not tried[s] then
                    seat = s
                    break
                end
            end
        end
        if not seat and FreeSeats == 0 then
            SetStatus("Siguiendo: no hay asientos libres (¿4/4?)")
            FollowSeatsFull = true
            return false
        end
        if not seat then
            tried = {}
            task.wait(0.2)
        else
            FollowSeatsFull = false
            _G.RJR_BoardStall = nil
            local SeatName = seat.Parent and seat.Parent.Name or "?"
            SetStatus("Siguiendo: pruebo el asiento " .. SeatName .. " (cambio cada " .. SeatTrySeconds .. " s)")
            local BoardOk, SeatTaken = BoardSeat(seat, SeatTrySeconds)
            if BoardOk then
                return true
            end
            if SeatTaken then
                SetStatus("Siguiendo: asiento " .. SeatName .. " ocupado por otro jugador, pruebo otro")
            end
            tried[seat] = true
            local _, _, humTried = GetCharacterParts()
            if humTried and SeatAttached(humTried) then
                Unseat()
            end
        end
    end
    return false
end
function FollowerHeartWait()
    pcall(function()
        if CurrentTween then
            CurrentTween:Cancel()
            CurrentTween = nil
        end
    end)
    Tweening = false
    Unseat()
    local StartAt = os.clock()
    local StatusAt = 0
    local LastTPPos = nil
    while _G.AutoLeviathanFull and _G.Mode == "Seguidor" do
        local Map = workspace:FindFirstChild("Map")
        local Heart = Map and Map:FindFirstChild("FrozenHeart")
        if not Heart then
            if NavigationOwner == "home-return" then NavigationOwner = nil end
            SetStatus("El corazón desapareció: subo al barco a seguir")
            return
        end
        if IsFrozenHeartHarpooned() then
            if _G.ReturnMode == "Home" then
                SetStatus("Corazón enganchado: me detengo y vuelvo a Tiki con el botón Home")
                PressHomeButton()
            else
                SetStatus("Corazón enganchado: me quedo a bordo para volver en barco")
                local boat = GetCaptainBoat()
                if boat then pcall(FollowerBoardSeat, boat) end
            end
            local securedAt = os.clock()
            repeat task.wait(0.5) until not _G.AutoLeviathanFull or not Heart.Parent or os.clock() - securedAt > 1800
            if NavigationOwner == "home-return" then NavigationOwner = nil end
            return
        end
        local hp = GetHeartPos(Heart)
        if hp and (LastTPPos == nil or (hp - LastTPPos).Magnitude > 20) then
            LastTPPos = hp
            _tp(LiveHeartCF(35), function()
                return not _G.AutoLeviathanFull
            end)
        end
        if os.clock() - StatusAt > 2 then
            StatusAt = os.clock()
            SetStatus("Esperando el corazón: me teletransporto (llevo " .. math.floor(os.clock() - StartAt) .. " s)")
        end
        task.wait(1)
    end
end
local function StartFollower()
    if FollowerRunning then
        return
    end
    FollowerRunning = true
    local function CaptainBackOnBoat()
        local boat = GetCaptainBoat()
        return IsCaptainOnBoat(boat)
    end
    task.spawn(function()
        local GateTweening = false
        while _G.AutoLeviathanFull and _G.Mode == "Seguidor" do
            if EnchantHandoff.Park("follower") then continue end
            StatusPrefix = "follow"
            local ok, err = pcall(function()
                local boat = GetCaptainBoat()
                local DriverSeat = boat and boat:FindFirstChild("VehicleSeat")
                local CaptainOn = boat ~= nil and IsCaptainOnBoat(boat)
                local Map = workspace:FindFirstChild("Map")
                local Heart = Map and Map:FindFirstChild("FrozenHeart")
                local HeartPos = Heart and GetHeartPos(Heart)
                local HeartGrabbed = HeartPos ~= nil and IsFrozenHeartHarpooned()
                if Heart then
                    FollowerHeartWait()
                    return
                end
                if HeartGrabbed then
                    if boat then
                        if not IsOnCaptainBoat(boat) then
                            SetStatus("Corazón enganchado: subo al cañón")
                            FollowerBoardSeat(boat)
                        else
                            SetStatus("En espera en el barco (corazón enganchado)")
                        end
                    else
                        if GetCaptainHRP() then
                            SetStatus("Corazón enganchado: sigo al capitán")
                            _tp(LiveCaptainTopCF(35), function()
                                return not _G.AutoLeviathanFull
                            end)
                        end
                    end
                    return
                end
                local LV = SeaAPI.Leviathan_Find()
                if LV then
                    if GateTweening then
                        GateTweening = false
                        pcall(function()
                            if CurrentTween then
                                CurrentTween:Cancel()
                                CurrentTween = nil
                            end
                        end)
                        Tweening = false
                        SetStatus("Leviathan apareció: cancelo el viaje a la puerta")
                    end
                    if boat and IsOnCaptainBoat(boat) then
                        if not Unseat() then
                            SetStatus("Leviathan apareció y no pude bajarme: reintentando")
                        else
                            SetStatus("Leviathan apareció: me bajo a pelear")
                        end
                    end
                    LastLeviathanSeen = os.clock()
                    SeaAPI.FightLeviathan(CaptainBackOnBoat, 10)
                    return
                end
                if boat and CaptainOn then
                    local Mob, Root, Skill = nil, nil, false
                    if _G.HuntFightEvents then
                        Mob, Root, Skill = SeaAPI.Sea_Mob(SeaAPI.SearchRange)
                    end
                    if Mob and Root then
                        SetStatus("El capitán sigue al timón: bajo a farmear " .. Mob.Name)
                        if not Unseat() then
                            SetStatus("No pude bajarme: sigo intentando pelear")
                        end
                        SeaAPI.FightSeaEvent(Mob, Root, Skill, function()
                            local MapNow = workspace:FindFirstChild("Map")
                            return SeaAPI.Leviathan_SegmentsExist()
                                or (MapNow and (MapNow:FindFirstChild("LeviathanGate")
                                    or MapNow:FindFirstChild("FrozenHeart")))
                        end)
                    elseif not IsOnCaptainBoat(boat) then
                        FollowerBoardSeat(boat)
                    else
                        SetStatus("En espera en el barco (capitán " .. (_G.FollowTarget or "?") .. " al timón)")
                    end
                else
                    if boat and IsOnCaptainBoat(boat) then
                        if not Unseat() then
                            SetStatus("El capitán bajó y yo no puedo: reintentando")
                        else
                            SetStatus("El capitán bajó: bajo también")
                        end
                    elseif not boat then
                        SetStatus("Barco del capitán perdido: peleo mientras compra otro")
                    end
                    local MapG = workspace:FindFirstChild("Map")
                    local Gate = MapG and MapG:FindFirstChild("LeviathanGate")
                    local Watcher = Gate and Gate:FindFirstChild("FrozenWatcherPart")
                    if Watcher and SeaAPI.Leviathan_SegmentsExist() then
                        if GateTweening then
                            GateTweening = false
                            pcall(function()
                                if CurrentTween then
                                    CurrentTween:Cancel()
                                    CurrentTween = nil
                                end
                            end)
                            Tweening = false
                            SetStatus("Leviathan apareció: fuerzo salir del viaje a la puerta")
                        end
                    elseif Watcher and os.clock() - LastLeviathanSeen >= 120 then
                        GateTweening = true
                        local WatcherPos = TargetPos(Watcher)
                        if WatcherPos then
                            SetStatus("La puerta del Leviathan apareció: me teletransporto")
                            _tp(LiveGateCF(5), function()
                                return (not _G.AutoLeviathanFull) or SeaAPI.Leviathan_SegmentsExist()
                            end)
                            GateTweening = false
                            RestorePlayerState()
                            SetStatus("En la puerta del Leviathan: esperando a que aparezca")
                        end
                    elseif Heart then
                        local HeartPos2 = GetHeartPos(Heart)
                        if HeartPos2 then
                            SetStatus("Me teletransporto al corazón")
                            _tp(LiveHeartCF(35), function()
                                return not _G.AutoLeviathanFull
                            end)
                        end
                    elseif os.clock() - LastLeviathanSeen < 120 then
                        local capHrp = GetCaptainHRP()
                        if capHrp then
                            SetStatus("Siguiendo al capitán (esperando el corazón)")
                            _tp(LiveCaptainTopCF(35), function()
                                return not _G.AutoLeviathanFull
                            end)
                        end
                    else
                        local Mob, Root, Skill = nil, nil, false
                        if _G.HuntFightEvents then
                            Mob, Root, Skill = SeaAPI.Sea_Mob(SeaAPI.SearchRange)
                        end
                        if Mob and Root then
                            SeaAPI.FightSeaEvent(Mob, Root, Skill, CaptainBackOnBoat)
                        else
                            SetStatus("El capitán está a pie, sin objetivo: en espera")
                            if not IsOnBoat() then
                                if GetCaptainHRP() then
                                    _tp(LiveCaptainTopCF(35), function()
                                        return not _G.AutoLeviathanFull
                                    end)
                                else
                                    _tp(LiveSelfCF(50), function()
                                        return not _G.AutoLeviathanFull
                                    end)
                                end
                            end
                        end
                    end
                end
            end)
            if not ok then
                task.wait(0.5)
            end
            if FollowSeatsFull and not IsOnBoat() then
                if GetCaptainHRP() then
                    _tp(LiveCaptainTopCF(35), function()
                        return not _G.AutoLeviathanFull
                    end)
                else
                    _tp(LiveSelfCF(50), function()
                        return not _G.AutoLeviathanFull
                    end)
                end
            end
            task.wait(0.2)
        end
        FollowerRunning = false
    end)
end
function GetStatusDetails()
    local lines = {}
    if not _G.AutoLeviathanFull then
        return T("notstarted")
    end
    lines[#lines + 1] = T("sec.mode") .. ": " .. ModeDisplay()
    if _G.Mode == "Seguidor" then
        lines[#lines + 1] = T("detail.follow") .. ": " .. (_G.FollowTarget ~= "" and _G.FollowTarget or T("detail.no.captain"))
    end
    local boat = nil
    if _G.Mode == "Capitán" then
        boat = GetOwnBoat()
    else
        boat = GetCaptainBoat()
    end
    if boat then
        lines[#lines + 1] = T("detail.teammates") .. ": " .. CountTeammatesOnBoat(boat) .. "/4"
    else
        lines[#lines + 1] = T("detail.teammates") .. ": " .. T("detail.no.boat")
    end
    local _, _, hum = GetCharacterParts()
    if hum and hum.SeatPart then
        lines[#lines + 1] = T("detail.seat") .. ": " .. hum.SeatPart.Name
    elseif hum then
        lines[#lines + 1] = T("detail.seat") .. ": " .. T("detail.not.seated")
    end
    local S = GetBribeStatus()
    if S ~= nil then
        if S == -1 then
            lines[#lines + 1] = T("detail.bribe") .. ": " .. T("bribe.cd")
        elseif S == 5 then
            lines[#lines + 1] = T("detail.bribe") .. ": " .. T("bribe.done")
        else
            lines[#lines + 1] = T("detail.bribe") .. ": " .. tostring(S) .. "/5"
        end
    else
        lines[#lines + 1] = T("detail.bribe") .. ": " .. T("bribe.unknown")
    end
    return table.concat(lines, "\n")
end
function GetTargetStatus()
    local lines = {}
    if not _G.AutoLeviathanFull then
        return T("notstarted")
    end
    local LV, part = SeaAPI.Leviathan_Find()
    if LV then
        local HP = SeaAPI.Leviathan_GetHP(LV)
        lines[#lines + 1] = T("tab.main") .. ": " .. LV.Name
            .. (HP and (" " .. T("target.hp") .. " " .. string.format("%.0f", HP)) or "")
    else
        local Map = workspace:FindFirstChild("Map")
        if Map and Map:FindFirstChild("LeviathanGate") then
            lines[#lines + 1] = T("tab.main") .. ": " .. T("target.gate")
        else
            lines[#lines + 1] = T("tab.main") .. ": " .. T("target.not.spawned")
        end
    end
    local Map2 = workspace:FindFirstChild("Map")
    local Heart = Map2 and Map2:FindFirstChild("FrozenHeart")
    if Heart then
        local P = GetHeartPos(Heart)
        if P and IsFrozenHeartHarpooned() then
            lines[#lines + 1] = T("target.heart") .. ": " .. T("target.hooked")
        else
            lines[#lines + 1] = T("target.heart") .. ": " .. T("target.spawned")
        end
    else
        lines[#lines + 1] = T("target.heart") .. ": " .. T("target.not.spawned")
    end
    return table.concat(lines, "\n")
end
local InfoUI = {
    Gui = nil,
    Rows = {},
    Conns = {},
    Cache = {},
    LvMax = {},
    C = {
        bg = Color3.fromRGB(14, 13, 22),
        card = Color3.fromRGB(30, 27, 44),
        accent = Color3.fromRGB(155, 95, 255),
        accent2 = Color3.fromRGB(70, 200, 255),
        text = Color3.fromRGB(238, 238, 246),
        muted = Color3.fromRGB(150, 146, 172),
        good = Color3.fromRGB(88, 222, 140),
        warn = Color3.fromRGB(255, 196, 82),
        bad = Color3.fromRGB(255, 96, 112),
        info = Color3.fromRGB(96, 190, 255),
        idle = Color3.fromRGB(118, 114, 138),
    },
}
function InfoUI.New(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end
function InfoUI.Round(inst, radius)
    return InfoUI.New("UICorner", { CornerRadius = UDim.new(0, radius) }, inst)
end
function InfoUI.Tween(inst, props, time)
    pcall(function()
        TweenService:Create(inst, TweenInfo.new(time or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end
function InfoUI.Collect()
    local d = {}
    local S = GetBribeStatus()
    if S == nil then
        d.bribe = { T("bribe.unknown"), "idle" }
    elseif S == -1 then
        d.bribe = { T("bribe.cd"), "warn" }
    elseif S == 5 then
        d.bribe = { T("bribe.done"), "good" }
    else
        d.bribe = { tostring(S) .. " / 5", "info" }
    end
    local boat = (_G.Mode == "Capitán") and GetOwnBoat() or GetCaptainBoat()
    if boat then
        local n = CountTeammatesOnBoat(boat)
        d.crew = { tostring(n) .. " / 4", n >= 4 and "good" or "warn" }
    else
        d.crew = { T("detail.no.boat"), "bad" }
    end
    local LV = SeaAPI.Leviathan_Find()
    local Map = workspace:FindFirstChild("Map")
    if LV then
        local HP = SeaAPI.Leviathan_GetHP(LV)
        local Max = LV:GetAttribute("MaxHealth")
        local Hum = LV:FindFirstChildOfClass("Humanoid")
        if Hum and Hum.MaxHealth > 0 then
            Max = Hum.MaxHealth
        end
        InfoUI.LvMax[LV] = math.max(InfoUI.LvMax[LV] or 0, tonumber(Max) or 0, HP or 0)
        local Frac = (HP and InfoUI.LvMax[LV] > 0) and math.clamp(HP / InfoUI.LvMax[LV], 0, 1) or nil
        d.lv = { HP and (T("target.hp") .. " " .. string.format("%.0f", HP)) or T("target.spawned"), "bad", Frac }
    elseif Map and Map:FindFirstChild("LeviathanGate") then
        d.lv = { T("target.gate"), "warn" }
    else
        d.lv = { T("target.not.spawned"), "idle" }
    end
    local Heart = Map and Map:FindFirstChild("FrozenHeart")
    if Heart then
        if GetHeartPos(Heart) and IsFrozenHeartHarpooned() then
            d.heart = { T("target.hooked"), "good" }
        else
            d.heart = { T("target.spawned"), "warn" }
        end
    else
        d.heart = { T("target.not.spawned"), "idle" }
    end
    d.status = (StatusText ~= "" and StatusText) or "-"
    d.running = _G.AutoLeviathanFull and true or false
    d.mode = ModeDisplay()
    return d
end
function InfoUI.MakeRow(order, key)
    local C = InfoUI.C
    local Row = InfoUI.New("Frame", {
        Name = key,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
        LayoutOrder = order,
    }, InfoUI.Gui.Body)
    local Dot = InfoUI.New("Frame", {
        BackgroundColor3 = C.idle,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.new(0, 7, 0, 7),
    }, Row)
    InfoUI.Round(Dot, 4)
    local Label = InfoUI.New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 0),
        Size = UDim2.new(0.45, -16, 1, 0),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
    }, Row)
    local Value = InfoUI.New("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0.55, 0, 1, 0),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
    }, Row)
    InfoUI.Rows[key] = { Dot = Dot, Label = Label, Value = Value }
    return InfoUI.Rows[key]
end
function CreateInfoUI()
    if InfoUI.Gui then
        return
    end
    local C = InfoUI.C
    local UIS = game:GetService("UserInputService")
    local G = {}
    InfoUI.Gui = G
    G.Screen = InfoUI.New("ScreenGui", {
        Name = "AutoLeviathanInfo",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 50,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, LocalPlayer:WaitForChild("PlayerGui"))
    G.Main = InfoUI.New("Frame", {
        Name = "Main",
        BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = InfoUI.SavedPos or UDim2.new(0.5, 0, 0, -10),
        Size = UDim2.new(0, 284, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Active = true,
    }, G.Screen)
    InfoUI.Round(G.Main, 12)
    InfoUI.New("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(200, 200, 215)),
    }, G.Main)
    local Stroke = InfoUI.New("UIStroke", {
        Color = Color3.new(1, 1, 1),
        Thickness = 1.5,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, G.Main)
    G.StrokeGrad = InfoUI.New("UIGradient", {
        Color = ColorSequence.new(C.accent, C.accent2),
        Rotation = 0,
    }, Stroke)
    InfoUI.New("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, G.Main)
    InfoUI.New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
    }, G.Main)
    G.Header = InfoUI.New("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 24),
        LayoutOrder = 1,
        Active = true,
    }, G.Main)
    G.RunDot = InfoUI.New("Frame", {
        BackgroundColor3 = C.idle,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 1, 0.5, 0),
        Size = UDim2.new(0, 9, 0, 9),
    }, G.Header)
    InfoUI.Round(G.RunDot, 5)
    G.RunGlow = InfoUI.New("UIStroke", {
        Color = C.idle,
        Thickness = 3,
        Transparency = 0.6,
    }, G.RunDot)
    InfoUI.New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 18, 0, 0),
        Size = UDim2.new(1, -110, 1, 0),
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "Auto Leviathan",
    }, G.Header)
    G.Badge = InfoUI.New("Frame", {
        BackgroundColor3 = C.accent,
        BackgroundTransparency = 0.72,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
    }, G.Header)
    InfoUI.Round(G.Badge, 10)
    InfoUI.New("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, G.Badge)
    G.BadgeText = InfoUI.New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(214, 190, 255),
        Text = "",
    }, G.Badge)
    local Divider = InfoUI.New("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
        LayoutOrder = 2,
    }, G.Main)
    InfoUI.New("UIGradient", {
        Color = ColorSequence.new(C.accent, C.accent2),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 0.85),
        }),
    }, Divider)
    G.Body = InfoUI.New("Frame", {
        Name = "Body",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 3,
    }, G.Main)
    InfoUI.New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
    }, G.Body)
    InfoUI.MakeRow(1, "bribe")
    InfoUI.MakeRow(2, "crew")
    InfoUI.MakeRow(3, "lv")
    G.BarBack = InfoUI.New("Frame", {
        Name = "LvBar",
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
        Size = UDim2.new(1, -16, 0, 5),
        LayoutOrder = 4,
        Visible = false,
    }, G.Body)
    InfoUI.Round(G.BarBack, 3)
    G.BarFill = InfoUI.New("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
    }, G.BarBack)
    InfoUI.Round(G.BarFill, 3)
    InfoUI.New("UIGradient", {
        Color = ColorSequence.new(C.bad, C.warn),
    }, G.BarFill)
    InfoUI.MakeRow(5, "heart")
    G.StatusBox = InfoUI.New("Frame", {
        Name = "Status",
        BackgroundColor3 = C.card,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 4,
    }, G.Main)
    InfoUI.Round(G.StatusBox, 8)
    InfoUI.New("UIPadding", {
        PaddingTop = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, G.StatusBox)
    InfoUI.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, G.StatusBox)
    G.StatusTitle = InfoUI.New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 14),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = C.accent2,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        Text = "",
    }, G.StatusBox)
    G.StatusText = InfoUI.New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(208, 206, 222),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        LayoutOrder = 2,
        Text = "",
    }, G.StatusBox)
    local Dragging, DragStart, StartPos = false, nil, nil
    local function IsPress(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
    end
    InfoUI.Conns[#InfoUI.Conns + 1] = G.Main.InputBegan:Connect(function(input)
        if IsPress(input) then
            Dragging, DragStart, StartPos = true, input.Position, G.Main.Position
        end
    end)
    InfoUI.Conns[#InfoUI.Conns + 1] = UIS.InputEnded:Connect(function(input)
        if IsPress(input) and Dragging then
            Dragging = false
            InfoUI.SavedPos = G.Main.Position
        end
    end)
    InfoUI.Conns[#InfoUI.Conns + 1] = UIS.InputChanged:Connect(function(input)
        if Dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - DragStart
            G.Main.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + delta.X,
                StartPos.Y.Scale, StartPos.Y.Offset + delta.Y)
        end
    end)
    InfoUI.Conns[#InfoUI.Conns + 1] = RunService.RenderStepped:Connect(function()
        local t = os.clock()
        G.StrokeGrad.Rotation = (t * 40) % 360
        if InfoUI.Cache.running then
            G.RunGlow.Transparency = 0.45 + 0.4 * math.abs(math.sin(t * 2.5))
        end
    end)
    InfoUI.Cache = {}
    UpdateInfoUI()
    if not InfoUI.SavedPos then
        InfoUI.Tween(G.Main, { Position = UDim2.new(0.5, 0, 0, 12) }, 0.35)
    end
end
function UpdateInfoUI()
    local G = InfoUI.Gui
    if not G or not G.Main.Parent then
        return
    end
    local C = InfoUI.C
    local ok, d = pcall(InfoUI.Collect)
    if not ok or not d then
        return
    end
    local Cache = InfoUI.Cache
    local function SetRow(key, label, entry)
        local row = InfoUI.Rows[key]
        if not row or not entry then
            return
        end
        local text, tone = entry[1], entry[2]
        if row.Label.Text ~= label then
            row.Label.Text = label
        end
        if row.Value.Text ~= text then
            row.Value.Text = text
        end
        if Cache[key] ~= tone then
            Cache[key] = tone
            local color = C[tone] or C.text
            InfoUI.Tween(row.Dot, { BackgroundColor3 = color })
            InfoUI.Tween(row.Value, { TextColor3 = (tone == "idle") and C.muted or color })
        end
    end
    SetRow("bribe", T("ui.bribe"), d.bribe)
    SetRow("crew", T("ui.teammates"), d.crew)
    SetRow("lv", T("tab.main"), d.lv)
    SetRow("heart", T("target.heart"), d.heart)
    local frac = d.lv[3]
    G.BarBack.Visible = frac ~= nil
    if frac and Cache.frac ~= frac then
        Cache.frac = frac
        InfoUI.Tween(G.BarFill, { Size = UDim2.new(frac, 0, 1, 0) }, 0.4)
    end
    if Cache.running ~= d.running then
        Cache.running = d.running
        local color = d.running and C.good or C.idle
        InfoUI.Tween(G.RunDot, { BackgroundColor3 = color })
        G.RunGlow.Color = color
        G.RunGlow.Transparency = d.running and 0.45 or 0.75
    end
    local badge = d.mode .. " · " .. (d.running and T("status.on") or T("status.off"))
    if G.BadgeText.Text ~= badge then
        G.BadgeText.Text = badge
    end
    local title = T("ui.details")
    if G.StatusTitle.Text ~= title then
        G.StatusTitle.Text = title
    end
    if G.StatusText.Text ~= d.status then
        G.StatusText.Text = d.status
    end
end
local function DestroyInfoUI()
    for _, conn in ipairs(InfoUI.Conns) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    InfoUI.Conns = {}
    InfoUI.Rows = {}
    InfoUI.Cache = {}
    local G = InfoUI.Gui
    InfoUI.Gui = nil
    if G and G.Screen then
        pcall(function()
            G.Screen:Destroy()
        end)
    end
end
task.spawn(function()
    while true do
        task.wait(0.5)
        if _G.ShowInfoUI then
            if not InfoUI.Gui then
                local okCreate, errCreate = pcall(CreateInfoUI)
                if not okCreate then
                    print("[Leviathan] InfoUI: " .. tostring(errCreate))
                    DestroyInfoUI()
                end
            end
            pcall(UpdateInfoUI)
        elseif InfoUI.Gui then
            DestroyInfoUI()
        end
    end
end)
RunService.Heartbeat:Connect(function()
    if tick() - LastAttackTime < 0.1 then
        return
    end
    if _G.AutoLeviathanFull and (_G.FastAttack or _G.FruitM1) then
        local _, _, hum = GetCharacterParts()
        if hum and not SeatAttached(hum) then
            if _G.FastAttack then pcall(Attack_Auto) end
            if _G.FruitM1 then pcall(CombatAPI.FruitM1) end
        end
        LastAttackTime = tick()
    end
end)
local function HandleAbility(abilityType)
    task.spawn(function()
        while true do
            if _G["Auto" .. abilityType] then
                if abilityType == "V4" then
                    local Awakening = LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild("Awakening")
                    if Awakening and Awakening:FindFirstChild("RemoteFunction") then
                        pcall(function()
                            Awakening.RemoteFunction:InvokeServer(true)
                        end)
                    end
                elseif abilityType == "V3" then
                    local Remotes = RS:FindFirstChild("Remotes")
                    local CommE2 = Remotes and Remotes:FindFirstChild("CommE")
                    if CommE2 then
                        pcall(function()
                            CommE2:FireServer("ActivateAbility")
                        end)
                    end
                end
            end
            task.wait(1)
        end
    end)
end
HandleAbility("V3")
HandleAbility("V4")
RunService.Heartbeat:Connect(function()
    if _G.AutoLeviathanFull and HRP then
        if not IsOnBoat() then
            HRP.AssemblyLinearVelocity = Vector3.zero
        end
    end
end)
local function DoRemoveFog()
    local layers = game:GetService("Lighting"):FindFirstChild("LightingLayers")
    if layers then
        layers:Destroy()
    end
end
local PerformanceAPI = {}
do
    local function ClickGameSetting(name, enableFirstButton)
        local gui = LocalPlayer:WaitForChild("PlayerGui", 15)
        local main = gui and gui:WaitForChild("Main", 15)
        local menu = main and main:WaitForChild("SettingsMenu", 15)
        local content = menu and menu:WaitForChild("Content", 15)
        local list = content and content:WaitForChild("ScrollingFrame", 15)
        local row = list and list:WaitForChild(name, 9)
        local button = row and row:WaitForChild(enableFirstButton and "FirstButton" or "SecondButton", 9)
        if button then firesignal(button.Activated) end
    end
    PerformanceAPI.ApplyAutoFastMode = function()
        task.spawn(function()
            pcall(function()
                ClickGameSetting("FastMode", true)
                local Env = (getgenv and getgenv()) or _G
                if Env.FastMode or Env.reducing then return end
                Env.reducing, Env.FastMode = true, true
                Env.FastModeCache = Env.FastModeCache or {}
                local Replicated = game:GetService("ReplicatedStorage")
                local function Reduce(descendants)
                    local sliceStarted = os.clock()
                    for _, item in next, descendants do
                        if item:IsA("BasePart") then
                            Env.FastModeCache[item] = item.Material
                            item.Material = Enum.Material.SmoothPlastic
                        elseif item:IsA("Texture") and not item:GetAttribute("Offset") then
                            item:Destroy()
                        end
                        if os.clock() - sliceStarted > 0.0083 then task.wait(); sliceStarted = os.clock() end
                    end
                end
                local map, unloaded = workspace:FindFirstChild("Map"), Replicated:FindFirstChild("Unloaded")
                if map then Reduce(map:GetDescendants()) end
                if unloaded then Reduce(unloaded:GetDescendants()) end
                local optimizer = LocalPlayer.PlayerScripts:FindFirstChild("OptimizerClientActor")
                if optimizer and optimizer.SendMessage then optimizer:SendMessage("Optimize", true) end
                Env.reducing = false
            end)
        end)
    end
    local FPSBoostHookDone = false
    local function ApplyFPSBoostToNew(obj)
        if not _G.FPSBoost then
            return
        end
        local ok = pcall(function()
            if obj:IsA("ParticleEmitter") then
                if obj.Parent and obj.Parent.Name ~= "ElectricFire" then
                    obj.Enabled = false
                    obj.Lifetime = NumberRange.new(0)
                end
            elseif obj:IsA("Trail") then
                obj.Lifetime = NumberRange.new(0)
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj.Transparency = 1
            elseif obj:IsA("Fire") or obj:IsA("SpotLight") or obj:IsA("Smoke") then
                obj.Enabled = false
            elseif obj:IsA("Explosion") then
                obj.BlastPressure, obj.BlastRadius = 1, 1
            elseif obj:IsA("BasePart") or obj:IsA("UnionOperation")
                or obj:IsA("CornerWedgePart") or obj:IsA("TrussPart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            end
        end)
        return ok
    end
    PerformanceAPI.ApplyFPSBoost = function()
        pcall(function() setfflag("RemoteEventSingleInvocationSizeLimit", "1500") end)
        task.spawn(function()
            pcall(function()
                local lighting = game:GetService("Lighting")
                local atmosphere = lighting:FindFirstChild("BaseAtmosphere")
                if atmosphere then atmosphere:Destroy() end
            end)
            pcall(function() settings().Rendering.QualityLevel = "Level01" end)
            pcall(function()
                local terrain = workspace.Terrain
                if terrain then
                    terrain.WaterWaveSize = 0
                    terrain.WaterWaveSpeed = 0
                    terrain.WaterReflectance = 0
                    terrain.WaterTransparency = 0
                end
            end)
            pcall(function()
                local lighting = game:GetService("Lighting")
                lighting.GlobalShadows = false
                for _, item in ipairs(lighting:GetDescendants()) do
                    if item:IsA("BlurEffect") then
                        item.Enabled = false
                    end
                end
            end)
            pcall(function()
                local sliceStarted = os.clock()
                for _, item in ipairs(game:GetDescendants()) do
                    if item:IsA("ParticleEmitter") or item:IsA("Trail") then
                        item.Lifetime = NumberRange.new(0)
                    elseif item:IsA("Decal") or item:IsA("Texture") then
                        item.Transparency = 1
                    elseif item:IsA("Fire") or item:IsA("SpotLight") or item:IsA("Smoke") then
                        item.Enabled = false
                    elseif item:IsA("Explosion") then
                        item.BlastPressure, item.BlastRadius = 1, 1
                    elseif item:IsA("BasePart") or item:IsA("UnionOperation") or item:IsA("CornerWedgePart") or item:IsA("TrussPart") then
                        item.Reflectance = 0
                    end
                    if os.clock() - sliceStarted >= 0.0042 then task.wait(); sliceStarted = os.clock() end
                end
            end)
            pcall(function()
                local replicated = game:GetService("ReplicatedStorage")
                local smooth = Enum.Material.SmoothPlastic
                local sliceStarted = os.clock()
                local folders = {}
                local map = workspace:FindFirstChild("Map")
                if map then folders[#folders + 1] = map end
                local unloaded = replicated:FindFirstChild("Unloaded")
                if unloaded then folders[#folders + 1] = unloaded end
                for _, folder in ipairs(folders) do
                    for _, item in ipairs(folder:GetDescendants()) do
                        if item:IsA("BasePart") then
                            item.Material = smooth
                        elseif item:IsA("Texture") and not item:GetAttribute("Offset") then
                            item:Destroy()
                        end
                        if os.clock() - sliceStarted >= 0.0042 then task.wait(); sliceStarted = os.clock() end
                    end
                end
            end)
            pcall(function()
                local optimizer = LocalPlayer.PlayerScripts:FindFirstChild("OptimizerClientActor")
                if optimizer and optimizer.SendMessage then optimizer:SendMessage("Optimize", true) end
            end)
            if FPSBoostHookDone then
                return
            end
            FPSBoostHookDone = true
            task.spawn(function()
                local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
                local waited = 0
                while not worldOrigin and waited < 60 do
                    task.wait(1)
                    waited = waited + 1
                    worldOrigin = workspace:FindFirstChild("_WorldOrigin")
                end
                if not worldOrigin then
                    return
                end
                worldOrigin.DescendantAdded:Connect(function(obj)
                    pcall(ApplyFPSBoostToNew, obj)
                end)
            end)
        end)
    end
end
local SailNoclipOn = false
local function ApplySailNoclip(on)
    local boats = workspace:FindFirstChild("Boats")
    if boats then
        for _, boat in ipairs(boats:GetChildren()) do
            for _, d in ipairs(boat:GetDescendants()) do
                if d:IsA("BasePart") and d.CanCollide == on then
                    d.CanCollide = not on
                end
            end
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        local char = p.Character
        if char then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") then
                    local want = false
                    if not on then
                        want = d.Name == "HumanoidRootPart"
                            or d.Name:find("LowerTorso") ~= nil
                            or d.Name:find("UpperTorso") ~= nil
                    end
                    if d.CanCollide ~= want then
                        d.CanCollide = want
                    end
                end
            end
        end
    end
end
RestoreWallClip = function()
    pcall(ApplySailNoclip, false)
end
_G.RJR_ResetMapNoclipState = function()
    if not _G.AutoLeviathanFull then EnchantHandoff.Release() end
    RestoreWallClip()
end
task.spawn(function()
    while task.wait(0.1) do
        local on = (os.clock() - LastSailAt) < 0.5
        if on or SailNoclipOn then
            pcall(ApplySailNoclip, on)
        end
        SailNoclipOn = on
    end
end)
do
local Aim = {
    Pos = nil, Part = nil, On = false, LastAt = 0, Token = 0, Rewrites = 0,
    HookReady = false, HookFailed = false, MT = nil, Old = nil,
    MouseReady = false, MouseMT = nil, MouseStore = nil, MouseOldIndex = nil, MouseOldNewIndex = nil,
}
local function RJR_AimGate()
    return _G.AutoLeviathanFull and _G.SilentAim and not NavigationOwner
end
local function RJR_AimPoint()
    local part = Aim.Part
    if part and part.Parent then
        return part.Position
    end
    return Aim.Pos and Aim.Pos.Position
end
local function RJR_InstallAimHook()
    if Aim.HookReady then
        return true
    end
    if Aim.HookFailed then
        return false
    end
    if type(getrawmetatable) ~= "function" or type(newcclosure) ~= "function" then
        Aim.HookFailed = true
        return false
    end
    local GetMethod = getnamecallmethod
    local CheckCaller = (type(checkcaller) == "function") and checkcaller or nil
    local TypeOf = typeof
    local ok = pcall(function()
        local MT = getrawmetatable(game)
        local OldNameCall = MT.__namecall
        setreadonly(MT, false)
        MT.__namecall = newcclosure(function(self, ...)
            if not Aim.On or not RJR_AimGate() then
                return OldNameCall(self, ...)
            end
            local method = GetMethod()
            if method ~= "FireServer" then
                return OldNameCall(self, ...)
            end
            if CheckCaller and CheckCaller() then
                return OldNameCall(self, ...)
            end
            local nm = self.Name
            if nm ~= "RemoteEvent" or select("#", ...) ~= 1 then
                return OldNameCall(self, ...)
            end
            local first = ...
            local kind = TypeOf(first)
            if kind ~= "Vector3" and kind ~= "CFrame" then
                return OldNameCall(self, ...)
            end
            local pos = RJR_AimPoint()
            if not pos or pos.X ~= pos.X or pos.Y < -500 then
                return OldNameCall(self, ...)
            end
            local replaced = (kind == "Vector3") and pos or CFrame.new(pos)
            Aim.Rewrites = Aim.Rewrites + 1
            return OldNameCall(self, replaced)
        end)
        setreadonly(MT, true)
        Aim.MT = MT
        Aim.Old = OldNameCall
    end)
    if not ok then
        Aim.HookFailed = true
        return false
    end
    Aim.HookReady = true
    return true
end
local function RJR_InstallMouseHook()
    if Aim.MouseReady then
        return true
    end
    if Aim.HookFailed then
        return false
    end
    local mod = RS:FindFirstChild("Mouse")
    if not mod then
        return false
    end
    local okReq, MouseMod = pcall(require, mod)
    if not okReq or type(MouseMod) ~= "table" then
        return false
    end
    local ok = pcall(function()
        local store = { Hit = rawget(MouseMod, "Hit"), Target = rawget(MouseMod, "Target") }
        local mt = getrawmetatable(MouseMod)
        if mt then
            setreadonly(mt, false)
        else
            mt = {}
            setmetatable(MouseMod, mt)
        end
        rawset(MouseMod, "Hit", nil)
        rawset(MouseMod, "Target", nil)
        local oldIndex = mt.__index
        local oldNewIndex = mt.__newindex
        local oldIndexIsFn = type(oldIndex) == "function"
        local oldIndexIsTable = type(oldIndex) == "table"
        local oldNewIndexIsFn = type(oldNewIndex) == "function"
        mt.__index = function(self, key)
            if key == "Hit" or key == "Target" then
                if Aim.On and RJR_AimGate() then
                    if key == "Hit" then
                        local pos = RJR_AimPoint()
                        if pos then
                            return CFrame.new(pos)
                        end
                    elseif Aim.Part then
                        return Aim.Part
                    end
                end
                local real = store[key]
                if real ~= nil then
                    return real
                end
            end
            if oldIndexIsFn then
                return oldIndex(self, key)
            end
            if oldIndexIsTable then
                return oldIndex[key]
            end
            return store[key]
        end
        mt.__newindex = function(self, key, value)
            if key == "Hit" or key == "Target" then
                store[key] = value
            elseif oldNewIndexIsFn then
                oldNewIndex(self, key, value)
            else
                rawset(self, key, value)
            end
        end
        setreadonly(mt, true)
        Aim.MouseMT = mt
        Aim.MouseStore = store
        Aim.MouseOldIndex = oldIndex
        Aim.MouseOldNewIndex = oldNewIndex
    end)
    Aim.MouseReady = ok
    return ok
end
local function RJR_UninstallMouseHook()
    if not Aim.MouseReady or not Aim.MouseMT then
        return
    end
    pcall(function()
        local mt = Aim.MouseMT
        setreadonly(mt, false)
        mt.__index = Aim.MouseOldIndex
        mt.__newindex = Aim.MouseOldNewIndex
        setreadonly(mt, true)
        local mod = RS:FindFirstChild("Mouse")
        local loaded, MouseMod = pcall(require, mod)
        if loaded and type(MouseMod) == "table" and Aim.MouseStore then
            rawset(MouseMod, "Hit", Aim.MouseStore.Hit)
            rawset(MouseMod, "Target", Aim.MouseStore.Target)
        end
    end)
    Aim.MouseReady = false
    Aim.MouseMT = nil
end
local function RJR_UninstallAimHook()
    RJR_UninstallMouseHook()
    if not Aim.HookReady or not Aim.MT then
        return
    end
    pcall(function()
        setreadonly(Aim.MT, false)
        Aim.MT.__namecall = Aim.Old
        setreadonly(Aim.MT, true)
    end)
    Aim.HookReady = false
    Aim.MT = nil
    Aim.Old = nil
end
local function RJR_SetAim(target)
    Aim.Pos, Aim.Part = nil, nil
    local kind = typeof(target)
    if kind == "Instance" then
        if target:IsA("BasePart") then
            Aim.Part = target
            Aim.Pos = target.CFrame
        elseif target:IsA("Model") then
            local part = CombatAPI.TargetPart(target)
            Aim.Part = part
            Aim.Pos = part and part.CFrame or nil
        end
    elseif kind == "CFrame" then
        Aim.Pos = target
    elseif kind == "Vector3" then
        Aim.Pos = CFrame.new(target)
    end
    Aim.On = Aim.Pos ~= nil and RJR_AimGate() and true or false
    if Aim.On then
        Aim.LastAt = os.clock()
        if not Aim.HookReady and not Aim.HookFailed then
            RJR_InstallAimHook()
        end
        if not Aim.MouseReady then
            RJR_InstallMouseHook()
        end
    end
end
RJR_AimBegin = function(target)
    Aim.Token = Aim.Token + 1
    RJR_SetAim(target or AttackModel)
    return Aim.On and Aim.Token or nil
end
RJR_AimEndSoon = function(delay, waitCasting)
    local token = Aim.Token
    task.delay(delay or 0.6, function()
        if waitCasting then
            local deadline = os.clock() + 6
            while Aim.Token == token and os.clock() < deadline and CombatAPI.StillCasting() do
                task.wait(0.05)
            end
        end
        if Aim.Token == token then
            Aim.Pos, Aim.Part, Aim.On = nil, nil, false
        end
    end)
end
_G.RJR_AimInstall = function()
    Aim.HookFailed = false
    local eventOk = RJR_InstallAimHook()
    local mouseOk = RJR_InstallMouseHook()
    if not eventOk then
        print("[Aim] este executor no permite getrawmetatable: no se puede interceptar los remotes")
    end
    return eventOk, mouseOk
end
_G.RJR_AimUninstall = RJR_UninstallAimHook
_G.RJR_AimStats = function()
    print(string.format("[Aim] remotes reescritos: %d | objetivo: %s | ventana: %s | hook: %s",
        Aim.Rewrites,
        Aim.Part and Aim.Part.Name or "ninguno",
        Aim.On and "abierta" or "cerrada",
        Aim.HookReady and "on" or "off"))
end
task.spawn(function()
    if _G.SilentAim then
        _G.RJR_AimInstall()
    end
    while task.wait(1) do
        if (Aim.HookReady or Aim.MouseReady) and not Aim.On and os.clock() - Aim.LastAt > 3 then
            RJR_UninstallAimHook()
        end
    end
end)
end
function Update_Character()
    Character = LocalPlayer.Character
    HD = Character and (Character:FindFirstChild("Humanoid") or Character:WaitForChild("Humanoid"))
    HRP = Character and (Character:FindFirstChild("HumanoidRootPart") or Character:WaitForChild("HumanoidRootPart"))
end
LocalPlayer.CharacterAdded:Connect(function()
    if _G.AutoLeviathanFull and _G.Mode == "Capitán" then
        pcall(function()
            local boats = workspace:FindFirstChild("Boats")
            if boats then
                local Marked = 0
                for _, boat in ipairs(boats:GetChildren()) do
                    if IsBeastHunterBoat(boat) and BoatOwnerMatch(boat, LocalPlayer) then
                        _G.RJR_AbandonedBoats[boat] = true
                        Marked = Marked + 1
                    end
                end
                if Marked > 0 then
                    print("[Leviathan] El capitán murió: abandonados " .. Marked .. " barcos viejos, pendientes de recompra")
                end
            end
        end)
    end
    task.wait(1)
    Update_Character()
    task.wait(2)
    Haki_Auto()
end)
LocalPlayer.CharacterRemoving:Connect(function()
    Character = nil
    HD = nil
    HRP = nil
    NoclipOn = false
    LastNoclipApply = 0
end)
local CraftStatus = "Desactivado"
local CraftQualityList = {
    { Key = "CommonScroll", Label = "Common Scroll" },
    { Key = "RareScroll", Label = "Rare Scroll" },
    { Key = "LegendaryScroll", Label = "Legendary Scroll" },
    { Key = "MythicalScroll", Label = "Mythical Scroll" },
}
local function CountValue(value)
    if type(value) == "table" then
        value = value.Quantity or value.Count or value.Amount or value.Value
    end
    return tonumber(value)
end
function CraftQualityList.GetLabel(Key)
    for _, scroll in ipairs(CraftQualityList) do
        if scroll.Key == Key then
            return scroll.Label
        end
    end
end
function CraftQualityList.GetKey(KeyOrLabel)
    if KeyOrLabel == nil then
        return nil
    end
    local normalized = tostring(KeyOrLabel):lower():gsub("%s+", ""):gsub("_", "")
    for _, scroll in ipairs(CraftQualityList) do
        local key = tostring(scroll.Key):lower():gsub("%s+", ""):gsub("_", "")
        local label = tostring(scroll.Label):lower():gsub("%s+", ""):gsub("_", "")
        if normalized == key or normalized == label then
            return scroll.Key
        end
    end
end
function CraftQualityList.Lookup(source, Key)
    if not source then
        return nil
    end
    local canonical = CraftQualityList.GetKey(Key) or Key
    local value = CountValue(source[canonical])
    if value == nil then
        local label = CraftQualityList.GetLabel(canonical) or tostring(Key)
        value = CountValue(source[label])
    end
    return value
end
function CraftQualityList.GetCount(Prog, Etc, Key)
    local canonical = CraftQualityList.GetKey(Key) or Key
    local preferred = (canonical == "MythicalScroll") and Etc or Prog
    local fallback = (preferred == Etc) and Prog or Etc
    local value = CraftQualityList.Lookup(preferred, canonical)
    if value == nil then
        value = CraftQualityList.Lookup(fallback, canonical)
    end
    return value or 0
end
function CraftQualityList.GetProgressView(Prog, Etc)
    local view = {}
    for key, value in pairs(Prog or {}) do
        view[key] = value
    end
    for _, scroll in ipairs(CraftQualityList) do
        local count = CraftQualityList.GetCount(Prog, Etc, scroll.Key)
        view[scroll.Key] = count
        view[scroll.Label] = count
    end
    return view
end
function CraftQualityList.GetNextUnlockKey(Recipes, Prog, Key, Depth)
    Depth = Depth or 0
    if Depth > #CraftQualityList then
        return nil, "depth"
    end
    local canonical = CraftQualityList.GetKey(Key) or Key
    local recipe = Recipes[canonical]
    if not recipe then
        return nil, "recipe", canonical
    end
    for progressKey, required in pairs(recipe.ProgressionRequirement or {}) do
        local dependency = CraftQualityList.GetKey(progressKey)
        local current = CraftQualityList.Lookup(Prog, progressKey) or 0
        local needed = tonumber(required) or 0
        if current < needed then
            if not dependency then
                return nil, "progress", progressKey, current, needed
            end
            return CraftQualityList.GetNextUnlockKey(Recipes, Prog, dependency, Depth + 1)
        end
    end
    for ingredientKey, required in pairs(recipe.Ingredients or {}) do
        if type(ingredientKey) == "string" then
            local dependency = CraftQualityList.GetKey(ingredientKey)
            local current = dependency and (CraftQualityList.Lookup(Prog, dependency) or 0) or nil
            local needed = tonumber(required) or 0
            if dependency and current < needed then
                return CraftQualityList.GetNextUnlockKey(Recipes, Prog, dependency, Depth + 1)
            end
        end
    end
    return canonical
end
local CraftRecipesCache = nil
local function GetCraftRecipes()
    if not CraftRecipesCache then
        local ok, r = pcall(function()
            return require(RS.Modules.Data.CraftingRecipes)
        end)
        if ok then
            CraftRecipesCache = r
        end
    end
    return CraftRecipesCache
end
local function GetCraftData()
    local RF = RS.Modules and RS.Modules:FindFirstChild("Net") and RS.Modules.Net:FindFirstChild("RF/GetCraftPlayerData")
    if not RF then
        return nil, nil
    end
    local ok, data = pcall(function()
        return RF:InvokeServer()
    end)
    if ok and type(data) == "table" then
        return data.EtcItems, data.CraftProgression
    end
    return nil, nil
end
local function CheckCraftRecipe(r, Etc, Prog)
    do
        for k, v in pairs(r.ProgressionRequirement or {}) do
            local current = CraftQualityList.Lookup(Prog, k) or 0
            local required = tonumber(v) or 0
            if current < required then
                return false, TranslateStatus("Falta progreso " .. tostring(k) .. " (" .. current .. "/" .. required .. ")")
            end
        end
        for k, v in pairs(r.Ingredients or {}) do
            if type(k) == "string" then
                local current = CountValue(Etc and Etc[k]) or 0
                local required = tonumber(v) or 0
                if current < required then
                    return false, TranslateStatus("Falta " .. k .. " (" .. current .. "/" .. required .. ")")
                end
            end
        end
        return true
    end
end
function TryCraft(key)
    local RF = RS.Modules and RS.Modules:FindFirstChild("Net") and RS.Modules.Net:FindFirstChild("RF/Craft")
    if not RF then
        return
    end
    pcall(function()
        RF:InvokeServer("Craft", key, 1, {})
    end)
end
task.spawn(function()
    while true do
        task.wait(5)
        local Q = _G.CraftQuality
        if not _G.AutoUnlockMythical then
            if not _G.AutoCraftScrolls or Q == nil or Q == "None" then
                if CraftStatus ~= T("craft.status.none") then
                    CraftStatus = T("craft.status.none")
                end
            else
                pcall(function()
                    local Etc, Prog = GetCraftData()
                    local Recipes = GetCraftRecipes()
                    if not Etc or not Prog or not Recipes then
                        CraftStatus = T("craft.status.error")
                        return
                    end
                    local target
                    local QKey = CraftQualityList.GetKey(Q)
                    for _, c in ipairs(CraftQualityList) do
                        if c.Label == Q or c.Key == QKey then
                            target = c
                            break
                        end
                    end
                    if not target then
                        return
                    end
                    local r = Recipes[target.Key]
                    if not r then
                        CraftStatus = TranslateStatus("Receta no encontrada: " .. target.Key)
                        return
                    end
                    local okC, miss = CheckCraftRecipe(r, Etc, CraftQualityList.GetProgressView(Prog, Etc))
                    if okC then
                        TryCraft(target.Key)
                        CraftStatus = TranslateStatus(target.Label .. ": fabricado")
                    else
                        CraftStatus = TranslateStatus(target.Label .. ": " .. miss)
                    end
                end)
            end
        end
    end
end)
local function StopAutoUnlockMythical(statusKey)
    _G.AutoUnlockMythical = false
    SaveConfig()
    if _G.RJR_AutoUnlockMythicalToggle then
        pcall(function()
            _G.RJR_AutoUnlockMythicalToggle:SetValue(false)
        end)
    end
    CraftStatus = T(statusKey)
end
function AutoUnlockMythicalStep()
    local Etc, Prog = GetCraftData()
    local Recipes = GetCraftRecipes()
    if not Etc or not Prog or not Recipes then
        CraftStatus = T("craft.status.error")
        return
    end
    if CraftQualityList.Pending then
        local pending = CraftQualityList.Pending
        local current = CraftQualityList.GetCount(Prog, Etc, pending.Key)
        if current > pending.Before then
            CraftQualityList.Pending = nil
            if pending.Key == "MythicalScroll" then
                local continueMythicalCrafting = _G.AutoCraftScrolls and _G.CraftQuality == "Mythical Scroll"
                StopAutoUnlockMythical("craft.unlock.done")
                if continueMythicalCrafting then
                    _G.AutoCraftScrolls = true
                    if _G.RJR_AutoCraftScrollsToggle then
                        pcall(function()
                            _G.RJR_AutoCraftScrollsToggle:SetValue(true)
                        end)
                    else
                        SaveConfig()
                    end
                end
                return
            end
        elseif os.clock() - pending.At < 15 then
            CraftStatus = T("craft.unlock.wait") .. ": " .. pending.Label
            return
        else
            CraftQualityList.Pending = nil
            if pending.Key == "MythicalScroll" and pending.Accepted then
                StopAutoUnlockMythical("craft.unlock.unknown")
                return
            end
        end
    end
    local craftKey, unlockError, detail, current, required =
        CraftQualityList.GetNextUnlockKey(Recipes, CraftQualityList.GetProgressView(Prog, Etc), "MythicalScroll")
    if not craftKey then
        if unlockError == "progress" then
            CraftStatus = TranslateStatus(
                "Falta progreso " .. tostring(detail) .. " (" .. tostring(current) .. "/" .. tostring(required) .. ")"
            )
        elseif unlockError == "ingredient" then
            CraftStatus = TranslateStatus("Falta " .. tostring(detail) .. " (" .. tostring(current) .. "/" .. tostring(required) .. ")")
        elseif unlockError == "recipe" then
            CraftStatus = TranslateStatus("Receta no encontrada: " .. tostring(detail))
        else
            CraftStatus = T("craft.status.error")
        end
        return
    end
    local recipe = Recipes[craftKey]
    if not recipe then
        CraftStatus = TranslateStatus("Receta no encontrada: " .. craftKey)
        return
    end
    local canCraft, missing = CheckCraftRecipe(recipe, Etc, CraftQualityList.GetProgressView(Prog, Etc))
    if not canCraft then
        CraftStatus = T("craft.unlock") .. ": " .. missing
        return
    end
    local RF = RS.Modules
        and RS.Modules:FindFirstChild("Net")
        and RS.Modules.Net:FindFirstChild("RF/Craft")
    local label = CraftQualityList.GetLabel(craftKey) or craftKey
    if not RF then
        CraftStatus = T("craft.unlock.retry") .. ": " .. label
        return
    end
    local ok, result = pcall(function()
        return RF:InvokeServer("Craft", craftKey, 1, {})
    end)
    if ok then
        CraftQualityList.Pending = {
            Key = craftKey,
            Before = CraftQualityList.GetCount(Prog, Etc, craftKey),
            At = os.clock(),
            Label = label,
            Accepted = result ~= nil and result ~= false,
        }
        if result == false or result == nil then
            CraftStatus = T("craft.unlock.retry") .. ": " .. label
        else
            CraftStatus = T("craft.unlock") .. ": " .. label
        end
    else
        CraftStatus = T("craft.unlock.retry") .. ": " .. label
    end
end
task.spawn(function()
    while true do
        task.wait(2)
        if _G.AutoUnlockMythical then
            local ok, err = pcall(AutoUnlockMythicalStep)
            if not ok then
                print("[DEBUG] AutoUnlockMythicalStep: " .. tostring(err))
                StopAutoUnlockMythical("craft.status.error")
            end
        end
    end
end)
local FruitStoreBlackList = {}
local FruitStoreFailCount = {}
local function FruitCommF()
    if CommF and CommF.Parent then
        return CommF
    end
    local remotes = RS:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end
local function GachaPull()
    local modules = RS:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    local gacha = net and net:FindFirstChild("RF/GachaNetworkRF")
    if not gacha then
        return false
    end
    pcall(function()
        gacha:InvokeServer({ Context = "Purchase", BoxName = "ZiolesGacha" })
    end)
    return true
end
task.spawn(function()
    while true do
        task.wait(120)
        if _G.AutoRandomFruit and HRP and HD and HD.Health > 0 then
            GachaPull()
        end
    end
end)
task.spawn(function()
    while task.wait(1) do
        if _G.AutoStoreFruits and HRP then
            local containers = { LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character }
            for _, container in ipairs(containers) do
                if container then
                    for _, tool in ipairs(container:GetChildren()) do
                        if tool:IsA("Tool") and string.find(tool.Name, "Fruit", 1, true) then
                            local original = tool:GetAttribute("OriginalName")
                            local key = original or tool.Name
                            if not FruitStoreBlackList[key] then
                                local home = tool.Parent
                                local comm = FruitCommF()
                                if comm then
                                    pcall(function()
                                        comm:InvokeServer("StoreFruit", key, tool)
                                    end)
                                end
                                task.wait(0.2)
                                if tool.Parent == home then
                                    local fails = (FruitStoreFailCount[key] or 0) + 1
                                    FruitStoreFailCount[key] = fails
                                    if fails >= 3 then
                                        FruitStoreBlackList[key] = true
                                    end
                                else
                                    FruitStoreFailCount[key] = nil
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)
local _ = (function()
do
    local LegacyCaptain = "\229\188\128\232\136\185"
    local LegacyFollower = "\232\183\159\233\154\143"
    if _G.Mode == LegacyCaptain then
        _G.Mode = "Capitán"
    elseif _G.Mode == LegacyFollower then
        _G.Mode = "Seguidor"
    end
end
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()
local LANGUAGE_LABELS = _G.RJR_LanguageLabels or { "English", "Español", "中文" }
local function NormalizeLanguage(value)
    local norm = _G.RJR_NormalizeLanguage
    if norm then
        return norm(value)
    end
    return value
end
_G.Language = NormalizeLanguage(_G.Language) or "English"
if getgenv and not _G.RJR_LangFromLoader then
    getgenv().language = _G.Language
end
local Window = Fluent:CreateWindow({
    Title = "RJR Hub | Auto Leviathan",
    SubTitle = "by Kismile",
    TabWidth = 160,
    Size = UDim2.fromOffset(606, 503),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.G,
})
local InputService = game:GetService("UserInputService")
local IsMobile = InputService.TouchEnabled and not InputService.KeyboardEnabled
do
    local BASE_W, BASE_H = 606, 503
    local MARGIN = 0.95
    local function FitWindowToViewport()
        local root = Window and Window.Root
        if not (root and root:IsA("GuiObject")) then
            return
        end
        local camera = workspace.CurrentCamera
        if not camera then
            task.defer(function()
                task.wait(0.5)
                FitWindowToViewport()
            end)
            return
        end
        local viewport = camera.ViewportSize
        if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
            return
        end
        local function FitAxis(base, viewportSize, fluentMin)
            local target = math.min(base, viewportSize * MARGIN)
            return math.max(target, math.min(fluentMin, viewportSize))
        end
        local width = math.floor(FitAxis(BASE_W, viewport.X, 470))
        local height = math.floor(FitAxis(BASE_H, viewport.Y, 380))
        local size = UDim2.fromOffset(width, height)
        local position = UDim2.fromOffset(
            math.floor((viewport.X - width) / 2),
            math.floor((viewport.Y - height) / 2)
        )
        root.Size = size
        root.Position = position
        Window.Size = size
        Window.Position = position
    end
    FitWindowToViewport()
    if IsMobile then
        local camera = workspace.CurrentCamera
        if camera then
            local lastX, lastY = camera.ViewportSize.X, camera.ViewportSize.Y
            camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                local viewport = camera.ViewportSize
                if viewport.X == lastX and viewport.Y == lastY then
                    return
                end
                lastX, lastY = viewport.X, viewport.Y
                if Window.Maximized then
                    return
                end
                FitWindowToViewport()
            end)
        end
    end
end
local Tabs = {
    Status   = Window:AddTab({ Title = T("tab.status"), Icon = "anchor" }),
    Combat   = Window:AddTab({ Title = T("tab.combat"), Icon = "swords" }),
    Perf     = Window:AddTab({ Title = T("tab.perf"), Icon = "activity" }),
    Extra    = Window:AddTab({ Title = T("tab.craft"), Icon = "package" }),
    Enchant  = Window:AddTab({ Title = T("tab.enchant"), Icon = "sparkles" }),
    Webhook  = Window:AddTab({ Title = T("tab.webhook"), Icon = "link" }),
    Config   = Window:AddTab({ Title = T("tab.config"), Icon = "settings" }),
    Announce = Window:AddTab({ Title = T("tab.announcement"), Icon = "megaphone" }),
}
local function SendNotify(title, content)
    pcall(function()
        Fluent:Notify({
            Title = title,
            Content = content,
            Duration = 3,
        })
    end)
end
local SectionKeys = {}
local ButtonKeys = {}
local ParagraphKeys = {}
local TabKeys = {
    { tab = Tabs.Status, key = "tab.status" },
    { tab = Tabs.Combat, key = "tab.combat" },
    { tab = Tabs.Perf, key = "tab.perf" },
    { tab = Tabs.Extra, key = "tab.craft" },
    { tab = Tabs.Enchant, key = "tab.enchant" },
    { tab = Tabs.Webhook, key = "tab.webhook" },
    { tab = Tabs.Config, key = "tab.config" },
    { tab = Tabs.Announce, key = "tab.announcement" },
}
local function SetSectionTitle(section, key)
    local root = section and section.Container and section.Container.Parent
    local label = root and root:FindFirstChildOfClass("TextLabel")
    if label then
        label.Text = T(key)
    end
end
local function SetTabTitle(tab, key)
    local label = tab and tab.Frame and tab.Frame:FindFirstChildOfClass("TextLabel")
    if label then
        label.Text = T(key)
    end
end
local ApplyLanguage
local StatusPara = Tabs.Status:AddParagraph({
    Title = T("status.current"),
    Content = T("notstarted"),
})
ParagraphKeys[#ParagraphKeys + 1] = { element = StatusPara, title = "status.current" }
local DetailPara = Tabs.Status:AddParagraph({
    Title = T("status.detail"),
    Content = T("notstarted"),
})
ParagraphKeys[#ParagraphKeys + 1] = { element = DetailPara, title = "status.detail" }
local TargetPara = Tabs.Status:AddParagraph({
    Title = T("status.target"),
    Content = T("notstarted"),
})
ParagraphKeys[#ParagraphKeys + 1] = { element = TargetPara, title = "status.target" }
task.spawn(function()
    local lastStatus, lastDetail, lastTarget = nil, nil, nil
    while task.wait(1) do
        pcall(function()
            if StatusText ~= lastStatus then
                lastStatus = StatusText
                StatusPara:SetDesc(StatusText)
            end
            local detail = GetStatusDetails()
            if detail ~= lastDetail then
                lastDetail = detail
                DetailPara:SetDesc(detail)
            end
            local target = GetTargetStatus()
            if target ~= lastTarget then
                lastTarget = target
                TargetPara:SetDesc(target)
            end
        end)
    end
end)
local playerListLocked = false
local rjrAutoFullLocked = false
local SuppressModeNotify = false
local LastLockNotice = 0
local function NotifyLocked(key)
    if os.clock() - LastLockNotice < 2 then
        return
    end
    LastLockNotice = os.clock()
    SendNotify(T("notify.locked.title"), T(key))
end
local SuppressLockCallback = false
local function RevertLockedOption(option, value)
    if not option then
        return
    end
    SuppressLockCallback = true
    pcall(option.SetValue, option, value)
    SuppressLockCallback = false
end
local function UpdateModeLocks()
    local isCaptain = _G.Mode == "Capitán"
    playerListLocked = isCaptain
end
local ModeSection = Tabs.Status:AddSection(T("sec.mode"))
SectionKeys[#SectionKeys + 1] = { element = ModeSection, key = "sec.mode" }
local ModeDropdown = ModeSection:AddDropdown("mode.select", {
    Title = T("mode.select"),
    Values = { T("mode.captain"), T("mode.follower") },
    Default = ModeDisplay(),
    Multi = false,
    Callback = function(Value)
        _G.Mode = (Value == T("mode.captain")) and "Capitán" or "Seguidor"
        SaveConfig()
        UpdateModeLocks()
        if not SuppressModeNotify then
            if _G.Mode == "Capitán" then
                SendNotify(T("sec.mode"), T("notify.mode.captain"))
            else
                SendNotify(T("sec.mode"), T("notify.mode.follower"))
            end
        end
        if _G.AutoLeviathanFull then
            if _G.Mode == "Capitán" then
                StartCaptain()
            else
                StartFollower()
            end
            StatusText = T("status.on") .. " (" .. ModeDisplay() .. ")"
        end
    end,
})
local TeamSection = Tabs.Status:AddSection(T("sec.team"))
SectionKeys[#SectionKeys + 1] = { element = TeamSection, key = "sec.team" }
local PlayerListOptions = {}
local PlayerDropdown
local PushedPlayerList
local function SamePlayerList(a, b)
    if not a or not b or #a ~= #b then
        return false
    end
    for i = 1, #a do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end
local function RefreshPlayerList()
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(list, player.Name)
        end
    end
    table.sort(list)
    if #list == 0 then
        list = { "--" }
    end
    PlayerListOptions = list
    if PlayerDropdown and not SamePlayerList(PushedPlayerList, list) then
        PushedPlayerList = list
        pcall(function()
            PlayerDropdown:SetValues(list)
        end)
    end
    if not playerListLocked
        and (_G.FollowTarget == nil or _G.FollowTarget == "" or _G.FollowTarget == "--") then
        _G.FollowTarget = list[1] or ""
        if _G.FollowTarget == "--" then
            _G.FollowTarget = ""
        end
        if PlayerDropdown then
            pcall(function()
                PlayerDropdown:SetValue(_G.FollowTarget)
            end)
        end
        SaveConfig()
    end
end
PlayerDropdown = TeamSection:AddDropdown("follow.player", {
    Title = T("follow.player"),
    Values = PlayerListOptions,
    Default = nil,
    Multi = false,
    Callback = function(Value)
        if SuppressLockCallback then
            return
        end
        if playerListLocked then
            NotifyLocked("notify.locked.player")
            if _G.FollowTarget and _G.FollowTarget ~= "" then
                RevertLockedOption(PlayerDropdown, _G.FollowTarget)
            end
            return
        end
        _G.FollowTarget = Value or ""
        SaveConfig()
    end,
})
local RefreshButton = TeamSection:AddButton({
    Title = T("refresh.btn"),
    Callback = function()
        RefreshPlayerList()
        SendNotify(T("sec.team"), T("notify.players.refreshed"))
    end,
})
ButtonKeys[#ButtonKeys + 1] = { element = RefreshButton, key = "refresh.btn" }
task.spawn(function()
    while true do
        task.wait(5)
        pcall(RefreshPlayerList)
    end
end)
local ReturnModeDropdown
local DestinationDropdown
local SoloSeaBoatDropdown
local TravelSection = Tabs.Status:AddSection(T("sec.travel"))
SectionKeys[#SectionKeys + 1] = { element = TravelSection, key = "sec.travel" }
TravelSection:AddInput("boat.speed", {
    Title = T("boat.speed"),
    Default = tostring(_G.BoatSpeed),
    Placeholder = "180",
    Numeric = true,
    Finished = false,
    Callback = function(Value)
        local speed = tonumber(Value)
        if speed then
            _G.BoatSpeed = math.clamp(speed, 50, 500)
            SaveConfig()
        end
    end,
})
TravelSection:AddInput("boat.height", {
    Title = T("boat.height"),
    Default = tostring(_G.BoatHeight),
    Placeholder = "100",
    Numeric = true,
    Finished = false,
    Callback = function(Value)
        local height = tonumber(Value)
        if height then
            _G.BoatHeight = math.clamp(height, 30, 500)
            _G.BoatLockY = _G.BoatHeight
            SaveConfig()
        end
    end,
})
TravelSection:AddInput("player.tween.speed", {
    Title = T("player.tween.speed"),
    Default = tostring(_G.PlayerTweenSpeed),
    Placeholder = "185",
    Numeric = true,
    Finished = false,
    Callback = function(Value)
        local speed = tonumber(Value)
        if speed then
            _G.PlayerTweenSpeed = math.clamp(speed, 50, 500)
            SaveConfig()
        end
    end,
})
ReturnModeDropdown = TravelSection:AddDropdown("return.mode", {
    Title = T("return.mode"),
    Values = { T("return.home"), T("return.boat") },
    Default = (_G.ReturnMode == "Home") and T("return.home") or T("return.boat"),
    Multi = false,
    Callback = function(Value)
        _G.ReturnMode = (Value == T("return.home")) and "Home" or "Boat"
        SaveConfig()
    end,
})
TravelSection:AddToggle("cruise.return", {
    Title = T("cruise.return"),
    Default = _G.CruiseReturn,
    Callback = function(State)
        _G.CruiseReturn = State
        SaveConfig()
    end,
})
local MainSection = Tabs.Status:AddSection(T("sec.main"))
SectionKeys[#SectionKeys + 1] = { element = MainSection, key = "sec.main" }
DestinationDropdown = MainSection:AddDropdown("destination", {
    Title = T("destination"),
    Values = { T("destination.tiki"), T("destination.hydra") },
    Default = (_G.LeviathanDestination == "Hydra") and T("destination.hydra") or T("destination.tiki"),
    Multi = false,
    Callback = function(Value)
        _G.LeviathanDestination = (Value == T("destination.hydra")) and "Hydra" or "Tiki"
        SaveConfig()
    end,
})
MainSection:AddToggle("ignite.lantern", {
    Title = T("ignite.lantern"),
    Default = _G.IgniteLantern,
    Callback = function(State)
        _G.IgniteLantern = State and true or false
        SaveConfig()
    end,
})
do
    local function releaseLantern()
        if NavigationOwner == "lantern" then
            NavigationOwner = nil
            ClearHover()
        end
    end
    local function lanternEvent()
        local origin = workspace:FindFirstChild("_WorldOrigin")
        local locations = origin and origin:FindFirstChild("Locations")
        return locations and locations:FindFirstChild("Freezing Hydra Island")
    end
    local function findUnlitLantern()
        local map = workspace:FindFirstChild("Map")
        local waterfall = map and map:FindFirstChild("Waterfall")
        local island = waterfall and waterfall:FindFirstChild("IslandModel")
        local dojo = island and island:FindFirstChild("DojoAddition")
        local names = { Green = "RelicGreen", Red = "RelicRed", Yellow = "RelicYellow" }
        for _, lantern in ipairs(dojo and dojo:GetChildren() or {}) do
            local relic = names[lantern.Name] and lantern:FindFirstChild(names[lantern.Name])
            local fire = relic and relic:FindFirstChild("RelicFire")
            local attachment = fire and fire:FindFirstChild("Attachment")
            local particle = attachment and attachment:FindFirstChild("Particle_1")
            if particle and not particle.Enabled then
                local prompt = lantern:FindFirstChildWhichIsA("ProximityPrompt", true)
                local part = lantern.PrimaryPart or lantern:FindFirstChildWhichIsA("BasePart", true)
                if prompt and part then return prompt, part end
            end
        end
    end
    local function lanternStep()
        if not _G.IgniteLantern or not lanternEvent() or EnchantHandoff.requested then releaseLantern(); return end
        if NavigationOwner and NavigationOwner ~= "lantern" then return end
        local client = workspace:FindFirstChild("HydraIslandClient")
        local remote = client and client:FindFirstChild("RemoteFunction")
        if not remote then return end
        local complete = remote:InvokeServer("Interacted")
        if not _G.IgniteLantern or not lanternEvent() or EnchantHandoff.requested then releaseLantern(); return end
        if NavigationOwner and NavigationOwner ~= "lantern" then return end
        if complete then releaseLantern(); return end
        local _, root, hum = GetCharacterParts()
        if not root or not hum or hum.Health <= 0 then releaseLantern(); return end
        if NavigationOwner ~= "lantern" then
            NavigationOwner = "lantern"
            if CurrentTween then pcall(function() CurrentTween:Cancel() end) end
            ClearHover()
            task.wait(0.2)
        end
        local function cancelled()
            return not _G.IgniteLantern or not lanternEvent() or EnchantHandoff.requested or NavigationOwner ~= "lantern"
        end
        if cancelled() then releaseLantern(); return end
        local destination = CFrame.new(5623.16259765625, 1207.139404296875, 913.849609375)
        if (root.Position - destination.Position).Magnitude > 300 then
            _tp(destination, cancelled, true)
            return
        end
        local prompt, part = findUnlitLantern()
        if not prompt then
            pcall(function() LocalPlayer:RequestStreamAroundAsync(destination.Position, 2) end)
            return
        end
        if (root.Position - part.Position).Magnitude > 8 then
            _tp(part.CFrame, function() return cancelled() or not part.Parent end, true)
            return
        end
        if cancelled() or not prompt.Parent or not prompt.Enabled then return end
        if fireproximityprompt then
            fireproximityprompt(prompt)
        else
            prompt:InputHoldBegin()
            task.wait(math.max(prompt.HoldDuration, 0) + 0.1)
            prompt:InputHoldEnd()
        end
    end
    task.spawn(function()
        while true do
            local ok = pcall(lanternStep)
            if not ok then releaseLantern() end
            task.wait(_G.IgniteLantern and 0.5 or 1)
        end
    end)
end
_G.RJR_AutoFullToggle = {
    Lock = function()
        rjrAutoFullLocked = true
    end,
    Unlock = function()
        rjrAutoFullLocked = false
    end,
}
local AutoFullToggle = MainSection:AddToggle("auto.full", {
    Title = T("auto.full"),
    Description = "",
    Default = _G.AutoLeviathanFull,
    Callback = function(State)
        if SuppressLockCallback then
            return
        end
        if rjrAutoFullLocked then
            NotifyLocked("notify.locked.solo")
            RevertLockedOption(AutoFullToggle, _G.AutoLeviathanFull)
            return
        end
        _G.AutoLeviathanFull = State
        StatusPrefix = ""
        if State then
            RefreshPlayerList()
            SaveConfig()
            if _G.Mode == "Capitán" then
                StartCaptain()
            else
                StartFollower()
            end
            StatusText = T("status.on") .. " (" .. ModeDisplay() .. ")"
            _G.RJR_BoatDeadArmed = true
            if _G.RJR_StartBoatDeadMonitor then
                _G.RJR_StartBoatDeadMonitor()
            end
        else
            NavigationOwner = nil
            StopTweenAll()
            _G.RJR_ResetMapNoclipState()
            StatusText = T("status.off")
        end
    end,
})
MainSection:AddToggle("solo.seafarm", {
    Title = T("solo.seafarm"),
    Default = _G.SoloSeaFarm,
    Callback = function(State)
        _G.SoloSeaFarm = State and true or false
        if State and _G.Mode ~= "Capitán" then
            _G.Mode = "Capitán"
            if ModeDropdown then
                pcall(function() ModeDropdown:SetValue(T("mode.captain")) end)
            end
            UpdateModeLocks()
        end
        SaveConfig()
        if State then
            _G.AutoLeviathanFull = true
            StatusPrefix = ""
            RefreshPlayerList()
            pcall(function()
                AutoFullToggle:SetValue(true)
            end)
            if _G.Mode == "Capitán" then
                StartCaptain()
            else
                StartFollower()
            end
            StatusText = T("status.on") .. " (" .. ModeDisplay() .. ")"
            if _G.RJR_AutoFullToggle and _G.RJR_AutoFullToggle.Lock then
                pcall(function()
                    _G.RJR_AutoFullToggle:Lock()
                end)
            end
            _G.RJR_BoatDeadArmed = true
            if _G.RJR_StartBoatDeadMonitor then
                _G.RJR_StartBoatDeadMonitor()
            end
        else
            local WasRunning = _G.AutoLeviathanFull
            StopTweenAll()
            _G.AutoLeviathanFull = false
            NavigationOwner = nil
            _G.RJR_ResetMapNoclipState()
            StatusPrefix = ""
            StatusText = T("status.stopped")
            if _G.RJR_AutoFullToggle and _G.RJR_AutoFullToggle.Unlock then
                pcall(function()
                    _G.RJR_AutoFullToggle:Unlock()
                end)
            end
            if WasRunning and AutoFullToggle then
                pcall(function() AutoFullToggle:SetValue(false) end)
                StatusText = T("status.stopped")
            end
        end
    end,
})
local SoloSeaBoatOptions = { "Sloop", "Caravel", "Brigade", "Enforcer", "Sentinel", "Guardian", "Beast Hunter" }
if not table.find(SoloSeaBoatOptions, _G.SoloSeaBoat) then _G.SoloSeaBoat = "Beast Hunter" end
SoloSeaBoatDropdown = MainSection:AddDropdown("solo.boat", {
    Title = T("solo.boat"),
    Values = SoloSeaBoatOptions,
    Default = _G.SoloSeaBoat,
    Multi = false,
    Callback = function(Value)
        if table.find(SoloSeaBoatOptions, Value) then
            _G.SoloSeaBoat = Value
            SaveConfig()
        end
    end,
})
MainSection:AddToggle("respawn.rebuy", {
    Title = T("respawn.rebuy"),
    Description = T("respawn.rebuy.desc"),
    Default = _G.RespawnRebuy,
    Callback = function(State)
        _G.RespawnRebuy = State
        SaveConfig()
        if State and _G.AutoLeviathanFull then
            _G.RJR_BoatDeadArmed = true
            if _G.RJR_StartBoatDeadMonitor then
                _G.RJR_StartBoatDeadMonitor()
            end
        end
    end,
})
MainSection:AddToggle("info.ui", {
    Title = T("info.ui"),
    Description = T("info.ui.desc"),
    Default = _G.ShowInfoUI,
    Callback = function(State)
        _G.ShowInfoUI = State
        SaveConfig()
        if State then
            CreateInfoUI()
        else
            DestroyInfoUI()
        end
    end,
})
local StopButton = MainSection:AddButton({
    Title = T("stop.btn"),
    Callback = function()
        StopTweenAll()
        _G.AutoLeviathanFull = false
        NavigationOwner = nil
        _G.RJR_ResetMapNoclipState()
        StatusPrefix = ""
        StatusText = T("status.stopped")
        if _G.SoloSeaFarm then
            _G.SoloSeaFarm = false
            SaveConfig()
            pcall(function()
                local SoloOpt = Fluent.Options and Fluent.Options["solo.seafarm"]
                if SoloOpt and SoloOpt.Value then
                    SoloOpt:SetValue(false)
                end
            end)
        end
        if _G.RJR_AutoFullToggle and _G.RJR_AutoFullToggle.Unlock then
            pcall(function()
                _G.RJR_AutoFullToggle:Unlock()
            end)
        end
        pcall(function() AutoFullToggle:SetValue(false) end)
        StatusText = T("status.stopped")
        SendNotify(T("stop.btn"), T("status.stopped"))
    end,
})
ButtonKeys[#ButtonKeys + 1] = { element = StopButton, key = "stop.btn" }
do
    local function ArrayCopy(t)
        local out = {}
        for _, v in ipairs(CheckSkillTable(t)) do
            out[#out + 1] = v
        end
        return out
    end
    local CombatSection = Tabs.Combat:AddSection(T("sec.combat"))
    SectionKeys[#SectionKeys + 1] = { element = CombatSection, key = "sec.combat" }
    if _G.SelectWeapon == "Blox Fruit" then
        _G.SelectWeapon = "Melee"
        SaveConfig()
    end
    CombatSection:AddDropdown("sel.weapon", {
        Title = T("sel.weapon"),
        Values = { "Melee", "Sword", "Gun" },
        Default = _G.SelectWeapon,
        Multi = false,
        Callback = function(Value)
            _G.SelectWeapon = Value
            SaveConfig()
        end,
    })
    CombatSection:AddDropdown("skill.melee", {
        Title = T("skill.melee"),
        Values = { "Z", "X", "C", "V" },
        Default = ArrayCopy(_G.SkillMelee),
        Multi = true,
        Callback = function(Value)
            _G.SkillMelee = CheckSkillTable(Value, true)
            SaveConfig()
        end,
    })
    CombatSection:AddDropdown("skill.sword", {
        Title = T("skill.sword"),
        Values = { "Z", "X" },
        Default = ArrayCopy(_G.SkillSword),
        Multi = true,
        Callback = function(Value)
            _G.SkillSword = CheckSkillTable(Value, true)
            SaveConfig()
        end,
    })
    CombatSection:AddDropdown("skill.fruit", {
        Title = T("skill.fruit"),
        Values = { "Z", "X", "C", "V", "F" },
        Default = ArrayCopy(_G.SkillFruit),
        Multi = true,
        Callback = function(Value)
            _G.SkillFruit = CheckSkillTable(Value, true)
            SaveConfig()
        end,
    })
    CombatSection:AddDropdown("skill.gun", {
        Title = T("skill.gun"),
        Values = { "Z", "X" },
        Default = ArrayCopy(_G.SkillGun),
        Multi = true,
        Callback = function(Value)
            _G.SkillGun = CheckSkillTable(Value, true)
            SaveConfig()
        end,
    })
    CombatSection:AddToggle("fruit.m1", {
        Title = T("fruit.m1"),
        Default = _G.FruitM1,
        Callback = function(State)
            _G.FruitM1 = State and true or false
            SaveConfig()
        end,
    })
    CombatSection:AddToggle("silent.aim", {
        Title = T("silent.aim"),
        Default = _G.SilentAim,
        Callback = function(State)
            _G.SilentAim = State
            if State then
                if _G.RJR_AimInstall then
                    pcall(_G.RJR_AimInstall)
                end
            else
                if _G.RJR_AimUninstall then
                    pcall(_G.RJR_AimUninstall)
                end
            end
            SaveConfig()
        end,
    })
    CombatSection:AddToggle("fast.attack", {
        Title = T("fast.attack"),
        Default = _G.FastAttack,
        Callback = function(State)
            _G.FastAttack = State
            SaveConfig()
        end,
    })
    CombatSection:AddToggle("dragon.farm", {
        Title = T("dragon.farm"),
        Default = _G.DragonGunFarm,
        Callback = function(State)
            _G.DragonGunFarm = State
            SaveConfig()
            if State then
                SeaAPI.StartDragonAttack()
            end
        end,
    })
    CombatSection:AddToggle("dragon.leviathan", {
        Title = T("dragon.leviathan"),
        Default = _G.DragonGunLeviathan,
        Callback = function(State)
            _G.DragonGunLeviathan = State
            SaveConfig()
            if State then
                SeaAPI.InitDragon()
            end
        end,
    })
    CombatSection:AddToggle("remove.fog", {
        Title = T("remove.fog"),
        Default = _G.RemoveFog,
        Callback = function(State)
            _G.RemoveFog = State
            SaveConfig()
            if State then
                DoRemoveFog()
            end
        end,
    })
    local HuntSection = Tabs.Combat:AddSection(T("sec.hunt"))
    SectionKeys[#SectionKeys + 1] = { element = HuntSection, key = "sec.hunt" }
    HuntSection:AddToggle("hunt.events", {
        Title = T("hunt.events"),
        Description = T("hunt.events.desc"),
        Default = _G.HuntFightEvents,
        Callback = function(State)
            if SuppressLockCallback then
                return
            end
            _G.HuntFightEvents = State and true or false
            SaveConfig()
        end,
    })
    local HuntEventDropdown = HuntSection:AddDropdown("hunt.select.events", {
        Title = T("hunt.select.events"),
        Description = T("hunt.select.events.desc"),
        Values = SeaAPI.SeaEventOptions,
        Default = ArrayCopy(_G.HuntSelectEvents),
        Multi = true,
    })
    HuntEventDropdown:OnChanged(function(Value)
        SeaAPI.SetSelection(Value)
        SaveConfig()
    end)
end
do
    local PerfSection = Tabs.Perf:AddSection(T("sec.performance"))
    SectionKeys[#SectionKeys + 1] = { element = PerfSection, key = "sec.performance" }
    PerfSection:AddToggle("auto.fast", {
        Title = T("auto.fast"),
        Default = _G.AutoFastMode,
        Callback = function(State)
            _G.AutoFastMode = State
            SaveConfig()
            if State then
                PerformanceAPI.ApplyAutoFastMode()
            end
        end,
    })
    PerfSection:AddToggle("fps.boost", {
        Title = T("fps.boost"),
        Default = _G.FPSBoost,
        Callback = function(State)
            _G.FPSBoost = State
            SaveConfig()
            if State then
                PerformanceAPI.ApplyFPSBoost()
            end
        end,
    })
    local HakiSection = Tabs.Perf:AddSection(T("sec.haki"))
    SectionKeys[#SectionKeys + 1] = { element = HakiSection, key = "sec.haki" }
    HakiSection:AddToggle("auto.buso", {
        Title = T("auto.buso"),
        Description = "",
        Default = _G.AutoBuso,
        Callback = function(State)
            _G.AutoBuso = State
            SaveConfig()
        end,
    })
    HakiSection:AddToggle("auto.ken", {
        Title = T("auto.ken"),
        Default = _G.AutoKen,
        Callback = function(State)
            _G.AutoKen = State
            SaveConfig()
        end,
    })
    HakiSection:AddToggle("auto.v3", {
        Title = T("auto.v3"),
        Default = _G.AutoV3,
        Callback = function(State)
            _G.AutoV3 = State
            SaveConfig()
        end,
    })
    HakiSection:AddToggle("auto.v4", {
        Title = T("auto.v4"),
        Default = _G.AutoV4,
        Callback = function(State)
            _G.AutoV4 = State
            SaveConfig()
        end,
    })
end
do
    local CraftPara = Tabs.Extra:AddParagraph({
        Title = T("craft.status"),
        Content = T("notstarted"),
    })
    ParagraphKeys[#ParagraphKeys + 1] = { element = CraftPara, title = "craft.status" }
    task.spawn(function()
        local lastCraft = nil
        while task.wait(1) do
            pcall(function()
                if CraftStatus ~= lastCraft then
                    lastCraft = CraftStatus
                    CraftPara:SetDesc(CraftStatus)
                end
            end)
        end
    end)
    local AutoCraftScrollsToggle
    AutoCraftScrollsToggle = Tabs.Extra:AddToggle("craft.auto", {
        Title = T("craft.auto"),
        Description = T("craft.auto.desc"),
        Default = _G.AutoCraftScrolls,
        Callback = function(State)
            _G.AutoCraftScrolls = State
            SaveConfig()
        end,
    })
    _G.RJR_AutoCraftScrollsToggle = AutoCraftScrollsToggle
    Tabs.Extra:AddDropdown("craft.quality", {
        Title = T("craft.quality"),
        Description = T("craft.quality.desc"),
        Values = { "None", "Common Scroll", "Rare Scroll", "Legendary Scroll", "Mythical Scroll" },
        Default = _G.CraftQuality,
        Multi = false,
        Callback = function(Value)
            _G.CraftQuality = Value or "None"
            SaveConfig()
        end,
    })
    Tabs.Extra:AddToggle("craft.roll", {
        Title = T("craft.roll"),
        Description = "",
        Default = _G.AutoRandomFruit,
        Callback = function(State)
            _G.AutoRandomFruit = State
            if State then
                GachaPull()
            end
            SaveConfig()
        end,
    })
    Tabs.Extra:AddToggle("craft.store", {
        Title = T("craft.store"),
        Description = "",
        Default = _G.AutoStoreFruits,
        Callback = function(State)
            _G.AutoStoreFruits = State
            SaveConfig()
        end,
    })
    local AutoUnlockToggle
    AutoUnlockToggle = Tabs.Extra:AddToggle("craft.unlock", {
        Title = T("craft.unlock"),
        Description = T("craft.unlock.desc"),
        Default = _G.AutoUnlockMythical,
        Callback = function(State)
            _G.AutoUnlockMythical = State

            if not State then
                CraftQualityList.Pending = nil
            end

            SaveConfig()
        end,
    })
    _G.RJR_AutoUnlockMythicalToggle = AutoUnlockToggle
    local ResetButton = Tabs.Extra:AddButton({
        Title = T("reset.data"),
        Callback = function()
            local args = {
                "BlackbeardReward",
                "Refund",
                "2"
            }
            pcall(function()
                local remotes = RS:FindFirstChild("Remotes")
                local CommF2 = remotes and remotes:FindFirstChild("CommF_")
                if CommF2 then
                    CommF2:InvokeServer(unpack(args))
                end
            end)
        end,
    })
    ButtonKeys[#ButtonKeys + 1] = { element = ResetButton, key = "reset.data" }

    local TP_ENCHANT_POS = Vector3.new(-15906.6494, 483.391998, 945.215027)
    local ManualEnchantActive = false
    local ManualEnchantToken = 0
    local GoEnchantToggle
    GoEnchantToggle = Tabs.Enchant:AddToggle("tp.enchant", {
        Title = T("tp.enchant"),
        Default = false,
        Callback = function(State)
            if State then
                if NavigationOwner and NavigationOwner ~= "manual-enchant" then
                    pcall(function() GoEnchantToggle:SetValue(false) end)
                    return
                end
                ManualEnchantToken = ManualEnchantToken + 1
                local token = ManualEnchantToken
                ManualEnchantActive = true
                _G.TeleportEnchantNPC = true
                NavigationOwner = "manual-enchant"
                task.spawn(function()
                    pcall(function()
                        local function cancelled()
                            return not ManualEnchantActive or ManualEnchantToken ~= token
                        end
                        pcall(function() LocalPlayer:RequestStreamAroundAsync(TP_ENCHANT_POS, 3) end)
                        for attempt = 1, 3 do
                            if cancelled() then break end
                            local _, root = GetCharacterParts()
                            if not root then break end
                            if (root.Position - TP_ENCHANT_POS).Magnitude <= 8 then
                                pcall(function() LocalPlayer:RequestStreamAroundAsync(TP_ENCHANT_POS, 3) end)
                                break
                            end
                            _tp(TP_ENCHANT_POS, cancelled, true)
                        end
                    end)
                    if ManualEnchantToken == token then
                        ManualEnchantActive = false
                        _G.TeleportEnchantNPC = false
                        if NavigationOwner == "manual-enchant" then
                            NavigationOwner = nil
                        end
                        pcall(ClearHover)
                        pcall(function() GoEnchantToggle:SetValue(false) end)
                    end
                end)
            else
                ManualEnchantActive = false
                _G.TeleportEnchantNPC = false
            end
        end,
    })
    local EnchantWeaponDropdown
    _G.EnchantWeaponType = (_G.EnchantWeaponType == "Gun") and "Gun" or "Sword"
    local function GetEnchantWeaponNames(weaponType)
        local names, seen, containers = {}, {}, {}
        if LocalPlayer.Character then table.insert(containers, LocalPlayer.Character) end
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if backpack then table.insert(containers, backpack) end
        for _, container in ipairs(containers) do
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and item:GetAttribute("WeaponType") == weaponType and not seen[item.Name] then
                    seen[item.Name] = true
                    table.insert(names, item.Name)
                end
            end
        end
        table.sort(names)
        return names
    end
    local initialEnchantWeaponNames = GetEnchantWeaponNames(_G.EnchantWeaponType)
    if not table.find(initialEnchantWeaponNames, _G.EnchantWeaponName) then
        _G.EnchantWeaponName = initialEnchantWeaponNames[1] or ""
    end
    local function RefreshEnchantWeaponNames()
        local names = GetEnchantWeaponNames(_G.EnchantWeaponType or "Sword")
        local selected = _G.EnchantWeaponName
        if not selected or not table.find(names, selected) then
            selected = names[1] or ""
            _G.EnchantWeaponName = selected
        end
        if EnchantWeaponDropdown then
            pcall(function() EnchantWeaponDropdown:SetValues(names) end)
            pcall(function() EnchantWeaponDropdown:SetValue(selected) end)
        end
        SaveConfig()
        if _G.RJR_EnchantViewer then pcall(_G.RJR_EnchantViewer.ReadCurrent, true) end
    end
    _G.RJR_EnchantStatusPara = Tabs.Enchant:AddParagraph({
        Title = T("enchant.status"),
        Content = T("status.off"),
    })
    ParagraphKeys[#ParagraphKeys + 1] = { element = _G.RJR_EnchantStatusPara, title = "enchant.status" }
    Tabs.Enchant:AddDropdown("enchant.weapon.type", {
        Title = T("enchant.weapon.type"),
        Values = { "Sword", "Gun" },
        Default = _G.EnchantWeaponType,
        Multi = false,
        Callback = function(Value)
            _G.EnchantWeaponType = (Value == "Gun") and "Gun" or "Sword"
            _G.EnchantWeaponName = ""
            RefreshEnchantWeaponNames()
        end,
    })
    EnchantWeaponDropdown = Tabs.Enchant:AddDropdown("enchant.weapon", {
        Title = T("enchant.weapon"),
        Values = initialEnchantWeaponNames,
        Default = _G.EnchantWeaponName ~= "" and _G.EnchantWeaponName or nil,
        Multi = false,
        Callback = function(Value)
            local previous = _G.EnchantWeaponName
            _G.EnchantWeaponName = tostring(Value or "")
            if previous ~= _G.EnchantWeaponName and _G.RJR_EnchantViewer then
                pcall(_G.RJR_EnchantViewer.SelectionChanged)
            end
            SaveConfig()
        end,
    })
    local RefreshEnchantButton = Tabs.Enchant:AddButton({
        Title = T("enchant.refresh"),
        Callback = RefreshEnchantWeaponNames,
    })
    ButtonKeys[#ButtonKeys + 1] = { element = RefreshEnchantButton, key = "enchant.refresh" }
    do
        if not table.find(_G.EnchantWanted, "Reaper") then
            table.insert(_G.EnchantWanted, "Reaper")
        end
        local restoringReaper = false
        local WantedDropdown = Tabs.Enchant:AddDropdown("enchant.wanted", {
            Title = T("enchant.wanted"),
            Values = { "Rot", "Burning", "Frozen", "Storm", "Reaper", "Thief" },
            Default = table.clone(_G.EnchantWanted),
            Multi = true,
        })
        WantedDropdown:OnChanged(function(Value)
            if restoringReaper then return end
            if type(Value) == "table" and Value.Reaper ~= true then
                Value.Reaper = true
                restoringReaper = true
                pcall(function() WantedDropdown:SetValue(Value) end)
                restoringReaper = false
            end
            local selected = { "Reaper" }
            if type(Value) == "table" then
                for _, name in ipairs({ "Rot", "Burning", "Frozen", "Storm", "Reaper", "Thief" }) do
                    if name ~= "Reaper" and Value[name] == true then table.insert(selected, name) end
                end
            end
            table.sort(selected)
            _G.EnchantWanted = selected
            SaveConfig()
            if _G.RJR_EnchantViewer then pcall(_G.RJR_EnchantViewer.SelectionChanged) end
        end)
    end
    _G.RJR_AutoEnchantOnHeartToggle = Tabs.Enchant:AddToggle("enchant.onheart", {
        Title = T("enchant.onheart"),
        Description = T("enchant.onheart.desc"),
        Default = _G.AutoEnchantOnHeart,
        Callback = function(State)
            _G.AutoEnchantOnHeart = State and true or false
            if _G.RJR_EnchantViewer then
                if State then
                    _G.RJR_EnchantViewer.Dismissed = false
                    pcall(_G.RJR_EnchantViewer.ReadCurrent, false)
                else
                    pcall(_G.RJR_EnchantViewer.CancelRead)
                end
            end
            if not _G.AutoEnchantOnHeart and NavigationOwner == "enchant" then
                NavigationOwner = nil
            end
            SaveConfig()
        end,
    })
    local SetSpawnRunning = false
    local SetSpawnButton = Tabs.Enchant:AddButton({
        Title = T("enchant.go.spawn"),
        Callback = function()
            if SetSpawnRunning then return end
            SetSpawnRunning = true
            SetStatus(T("enchant.spawn.wait"))
            task.spawn(function()
                local ok, err = xpcall(function()
                    local previousOwner = NavigationOwner
                    if previousOwner == "enchant" or previousOwner == "manual-enchant" then
                        warn("[SetSpawn] blocked by active navigation:", previousOwner)
                        SetStatus(T("enchant.spawn.busy") .. ": " .. tostring(previousOwner))
                        return
                    end
                    if previousOwner then
                        warn("[SetSpawn] taking navigation from:", tostring(previousOwner))
                    end
                    NavigationOwner = "set-spawn"
                    if CurrentTween then
                        pcall(function() CurrentTween:Cancel() end)
                        CurrentTween = nil
                    end
                    _G.StopTween = false
                    pcall(ClearHover)
                    warn("[SetSpawn] navigation lock acquired; searching NPC")
                    SetStatus(T("enchant.spawn.search"))
                    local spawnStand = CFrame.new(-16276.5098, 49.224823, 538.23468,
                        0.890063882, 4.41327472e-08, 0.455835819,
                        -6.19365181e-08, 1, 2.41198901e-08,
                        -0.455835819, -4.9701125e-08, 0.890063882)
                    local tikiPosition = spawnStand.Position
                    local function cancelled()
                        return _G.StopTween or NavigationOwner ~= "set-spawn"
                    end
                    local function loadTiki()
                        pcall(function() LocalPlayer:RequestStreamAroundAsync(tikiPosition, 3) end)
                    end
                    local function findSpawn()
                        local candidates, seen = {}, {}
                        for _, obj in ipairs(workspace:GetDescendants()) do
                            if obj:IsA("Model") then
                                local internalName = obj:GetAttribute("InternalName")
                                local internalValue = obj:FindFirstChild("InternalName", true)
                                if internalValue and internalValue:IsA("StringValue") then
                                    internalName = internalValue.Value
                                end
                                local normalizedName = string.lower(obj.Name):gsub("[%s_%-]", "")
                                local normalizedInternal = string.lower(tostring(internalName or "")):gsub("[%s_%-]", "")
                                local exact = normalizedInternal == "spawnpoint"
                                    or normalizedName == "spawnpoint"
                                    or normalizedName == "setspawnpoint"
                                    or normalizedName == "sethomepoint"
                                local possible = exact
                                    or normalizedName:find("spawn", 1, true) ~= nil
                                    or normalizedName:find("homepoint", 1, true) ~= nil
                                if possible and not seen[obj] then
                                    local part = obj:FindFirstChild("HumanoidRootPart")
                                        or obj.PrimaryPart
                                        or obj:FindFirstChildWhichIsA("BasePart", true)
                                    if part then
                                        seen[obj] = true
                                        local distance = (part.Position - tikiPosition).Magnitude
                                        if distance <= 100 then
                                            table.insert(candidates, {
                                                model = obj,
                                                part = part,
                                                exact = exact,
                                                distance = distance,
                                            })
                                        end
                                    end
                                end
                            end
                        end
                        table.sort(candidates, function(a, b)
                            if a.exact ~= b.exact then return a.exact end
                            return a.distance < b.distance
                        end)
                        return candidates[1]
                    end
                    SetStatus(T("enchant.spawn.move"))
                    _tp(spawnStand, cancelled, true)
                    if cancelled() then return end
                    local _, root = GetCharacterParts()
                    if not root or (root.Position - tikiPosition).Magnitude > 8 then
                        SetStatus(T("enchant.spawn.cancelled"))
                        return
                    end
                    loadTiki()
                    local target
                    local deadline = os.clock() + 5
                    repeat
                        if cancelled() then return end
                        target = findSpawn()
                        if target then break end
                        task.wait(0.2)
                    until os.clock() >= deadline
                    if not target then
                        SetStatus(T("enchant.spawn.notfound"))
                        return
                    end

                    SetStatus(T("enchant.spawn.move"))
                    if cancelled() or not target.part.Parent then return end
                    local _, nearRoot = GetCharacterParts()
                    if not nearRoot then return end
                    if (nearRoot.Position - target.part.Position).Magnitude > 8 then
                        _tp(target.part.CFrame + Vector3.new(0, 3, 0), function()
                            return cancelled() or not target.part.Parent
                        end, true)
                    end
                    local _, hrp = GetCharacterParts()
                    local arrived = not cancelled() and hrp
                        and target.part.Parent ~= nil
                        and (hrp.Position - target.part.Position).Magnitude <= 8
                    if not arrived then
                        SetStatus(T("enchant.spawn.cancelled"))
                        return
                    end
                    warn("[SetSpawn] reached NPC; invoking spawn setup")

                    local net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
                    local analytics = net and net:FindFirstChild("RE/RobloxAnalytics")
                    local remotes = RS:FindFirstChild("Remotes")
                    local commF = remotes and remotes:FindFirstChild("CommF_")
                    pcall(function()
                        if analytics then analytics:FireServer({ Context = "SpokeToNPC", InternalName = "SpawnPoint" }) end
                    end)
                    pcall(function()
                        if commF then commF:InvokeServer("SetSpawnPoint") end
                    end)
                    local confirmed = false
                    local started = os.clock()
                    while os.clock() - started < 4 do
                        local data = LocalPlayer:FindFirstChild("Data")
                        local lastSpawn = data and data:FindFirstChild("LastSpawnPoint")
                        if lastSpawn and (lastSpawn.Value == "Tiki" or lastSpawn.Value == "Tiki2") then
                            confirmed = true
                            break
                        end
                        task.wait(0.2)
                    end
                    SetStatus(T(confirmed and "enchant.spawn.done" or "enchant.spawn.failed"))
                end, debug.traceback)
                if NavigationOwner == "set-spawn" then
                    NavigationOwner = nil
                end
                SetSpawnRunning = false
                pcall(ClearHover)
                if not ok then
                    SetStatus("Error al fijar el punto de aparición en Tiki: " .. tostring(err))
                end
            end)
        end,
    })
    ButtonKeys[#ButtonKeys + 1] = { element = SetSpawnButton, key = "enchant.go.spawn" }
end
do
    local WebhookSendLock = false
    local AvatarCache = {}
    local function GetAvatarImage(userId)
        userId = tostring(userId)
        if AvatarCache[userId] then
            return AvatarCache[userId]
        end
        local fallback = "https://thumbnails.roblox.com/v1/users/avatar?userIds=" .. userId
            .. "&size=420x420&format=Png&isCircular=false"
        local avatarReq = (syn and syn.request) or (http and http.request) or http_request or request
        local found
        if avatarReq then
            local ok, resp = pcall(avatarReq, {
                Url = fallback,
                Method = "GET",
            })
            if ok and resp and (resp.StatusCode or resp.statusCode) == 200 then
                local body = resp.Body or resp.body or ""
                local okDec, data = pcall(HttpService.JSONDecode, HttpService, body)
                if okDec and type(data) == "table" and data.data and type(data.data[1]) == "table" then
                    found = data.data[1].imageUrl
                end
            end
        end
        if not found then
            found = fallback
        end
        AvatarCache[userId] = found
        return found
    end
    local function SendWebhook(content, title, onDone, mentionEveryone, colorOverride, footerDetails)
        if _G.WebhookURL == nil or _G.WebhookURL == "" then
            if onDone then onDone(false) end
            return false
        end
        if WebhookSendLock then
            if onDone then onDone(false) end
            return false
        end
        local req = (syn and syn.request) or (http and http.request) or http_request or request
        local httpPost = http and http.post
        if not req and not httpPost then
            if onDone then onDone(false) end
            return false, "no request api"
        end
        WebhookSendLock = true
        task.spawn(function()
            local ok = false
            pcall(function()
                local HttpServiceLocal = game:GetService("HttpService")
                local payload, headers
                headers = { ["Content-Type"] = "application/json" }
                do
                    local titleStr = title or "Auto Leviathan"
                    local embedColor
                    if titleStr:find("Leviathan", 1, true) then
                        embedColor = 0x9C27B0
                    elseif titleStr:find("Corazón", 1, true) or titleStr:find("Heart", 1, true) then
                        embedColor = 0x1E88E5
                    elseif titleStr:find("Soborno", 1, true) or titleStr:find("Bribe", 1, true) then
                        embedColor = 0xFB8C00
                    elseif titleStr:find("Jugadores", 1, true) or titleStr:find("Players", 1, true) then
                        embedColor = 0xE53935
                    else
                        embedColor = 0x32CD32
                    end
                    embedColor = colorOverride or embedColor
                    local fields = {}
                    local descriptions = {}
                    for line in (content or ""):gmatch("[^\n]+") do
                        local k, v = line:match("^(.-):%s*(.*)$")
                        if k and v and v ~= "" then
                            fields[#fields + 1] = {
                                name = k:gsub("^%s*(.-)%s*$", "%1"),
                                value = v:gsub("^%s*(.-)%s*$", "%1"),
                                inline = true,
                            }
                        else
                            descriptions[#descriptions + 1] = line
                        end
                    end
                    if #fields == 0 then
                        fields = { { name = " ", value = table.concat(descriptions, "\n"), inline = false } }
                    end
                    local userFields = {
                        { name = T("wh.field.user"), value = LocalPlayer.Name, inline = true },
                        { name = T("wh.field.display"), value = LocalPlayer.DisplayName, inline = true },
                        { name = T("wh.field.uid"), value = string.format("[%d](https://www.roblox.com/users/%d/profile)", LocalPlayer.UserId, LocalPlayer.UserId), inline = true },
                    }
                    local finalFields = {}
                    for _, f in ipairs(fields) do
                        finalFields[#finalFields + 1] = f
                    end
                    for _, f in ipairs(userFields) do
                        finalFields[#finalFields + 1] = f
                    end
                    local SenderName = (_G.WebhookUsername and _G.WebhookUsername ~= "") and _G.WebhookUsername or "Auto Leviathan"
                    payload = {
                        username = SenderName,
                        avatar_url = GetAvatarImage(LocalPlayer.UserId),
                        embeds = {{
                            color = tonumber("0x" .. string.format("%X", embedColor)),
                            title = titleStr,
                            description = (#descriptions > 0) and table.concat(descriptions, "\n") or nil,
                            thumbnail = { url = GetAvatarImage(LocalPlayer.UserId) },
                            fields = finalFields,
                            footer = {
                                text = (footerDetails and (footerDetails .. "\n") or "") .. SenderName .. " · " .. os.date("%Y-%m-%d %H:%M:%S"),
                                icon_url = GetAvatarImage(LocalPlayer.UserId),
                            },
                        }}
                    }
                    if mentionEveryone then
                        payload.content = "@everyone"
                    end
                end
                local resp
                if httpPost and not req then
                    resp = httpPost(_G.WebhookURL, HttpServiceLocal:JSONEncode(payload), headers)
                else
                    resp = req({
                        Url = _G.WebhookURL,
                        Method = "POST",
                        Headers = headers,
                        Body = HttpServiceLocal:JSONEncode(payload)
                    })
                end
                local code = resp and (resp.StatusCode or resp.statusCode or resp.Status or resp.status)
                ok = code == nil or code == 200 or code == 204
                if not ok then
                    print("[Webhook] envio fallido HTTP " .. tostring(code))
                end
            end)
            WebhookSendLock = false
            if onDone then
                onDone(ok)
            end
        end)
        return true
    end
    local WebhookStatusPara = Tabs.Webhook:AddParagraph({
        Title = T("webhook.status"),
        Content = T("webhook.off"),
    })
    ParagraphKeys[#ParagraphKeys + 1] = { element = WebhookStatusPara, title = "webhook.status" }
    local function SendWebhookUI(content, title, mentionEveryone, colorOverride, footerDetails)
        local okCall, err = SendWebhook(content, title, function(ok)
            if ok then
                WebhookStatusPara:SetDesc(T("webhook.sent") .. os.date("%H:%M:%S"))
            else
                WebhookStatusPara:SetDesc(T("wh.sendfailed"))
            end
        end, mentionEveryone, colorOverride, footerDetails)
        if not okCall then
            WebhookStatusPara:SetDesc(T("wh.sendfailed") .. (err and (" (" .. tostring(err) .. ")") or ""))
        end
    end
    local function GetMaterialCounts()
        local Etc = GetCraftData()
        local ScaleT, HeartT, ScrollT = "0", "0", ""
        if Etc then
            for k, v in pairs(Etc) do
                if type(v) == "number" then
                    local key = tostring(k)
                    if key:find("Leviathan") ~= nil and key:find("Scale") ~= nil then
                        ScaleT = tostring(v)
                    elseif key:find("Leviathan") ~= nil and key:find("Heart") ~= nil then
                        HeartT = tostring(v)
                    elseif key:find("Scroll") ~= nil then
                        if ScrollT == "" then
                            ScrollT = key .. ": " .. tostring(v)
                        else
                            ScrollT = ScrollT .. ", " .. key .. ": " .. tostring(v)
                        end
                    end
                end
            end
        end
        return ScaleT, HeartT, ScrollT
    end
    local function GetHeartCount()
        local Etc = GetCraftData()
        if type(Etc) ~= "table" then
            return nil
        end
        local Count = 0
        for k, v in pairs(Etc) do
            if type(v) == "number" then
                local key = tostring(k)
                if key:find("Leviathan") ~= nil and key:find("Heart") ~= nil then
                    Count = v
                end
            end
        end
        return Count
    end
    local function GetScrollCounts()
        local Etc = GetCraftData()
        if type(Etc) ~= "table" then
            return nil
        end
        local Out = {}
        for k, v in pairs(Etc) do
            if type(v) == "number" and tostring(k):find("Scroll") ~= nil then
                Out[tostring(k)] = v
            end
        end
        return Out
    end
    local function BuildProgressMsg()
        local ScaleT, HeartT, ScrollT = GetMaterialCounts()
        return T("wh.bribe") .. ": " .. StatusText
            .. "\n" .. T("wh.material") .. ": Leviathan Scale: " .. ScaleT .. ", Leviathan Heart: " .. HeartT
            .. "\n" .. T("wh.scroll") .. ": " .. (ScrollT == "" and T("wh.none") or ScrollT)
            .. "\n" .. T("wh.crafted") .. ": " .. CraftStatus
    end
    Tabs.Webhook:AddInput("webhook.url", {
        Title = T("webhook.url"),
        Description = T("webhook.url.desc"),
        Default = _G.WebhookURL,
        Placeholder = "https://discord.com/api/webhooks/...",
        Finished = true,
        Callback = function(Text)
            _G.WebhookURL = tostring(Text or "")
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddInput("webhook.username", {
        Title = T("webhook.username"),
        Description = T("webhook.username.desc"),
        Default = _G.WebhookUsername,
        Placeholder = "Auto Leviathan",
        Finished = true,
        Callback = function(Text)
            _G.WebhookUsername = tostring(Text or "")
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.auto", {
        Title = T("webhook.auto"),
        Description = T("webhook.auto.desc"),
        Default = _G.AutoWebhook,
        Callback = function(State)
            _G.AutoWebhook = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddInput("webhook.interval", {
        Title = T("webhook.interval"),
        Description = "",
        Default = tostring(_G.WebhookInterval or 60),
        Placeholder = "60",
        Numeric = true,
        Finished = false,
        Callback = function(Text)
            local n = tonumber(Text)
            if n and n > 0 then
                _G.WebhookInterval = math.floor(n)
                SaveConfig()
            end
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.progress", {
        Title = T("webhook.send.progress"),
        Description = T("webhook.send.progress.desc"),
        Default = _G.WebhookSendProgress,
        Callback = function(State)
            _G.WebhookSendProgress = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.enchant", {
        Title = T("webhook.send.enchant"),
        Description = "",
        Default = _G.WebhookSendEnchantResult,
        Callback = function(State)
            _G.WebhookSendEnchantResult = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.bribe", {
        Title = T("webhook.send.bribe"),
        Description = T("webhook.send.bribe.desc"),
        Default = _G.WebhookSendBribeReady,
        Callback = function(State)
            _G.WebhookSendBribeReady = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.leviathan", {
        Title = T("webhook.send.leviathan"),
        Description = "",
        Default = _G.WebhookSendLeviathan,
        Callback = function(State)
            _G.WebhookSendLeviathan = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.heartspawn", {
        Title = T("webhook.send.heartspawn"),
        Description = "",
        Default = _G.WebhookSendHeartSpawn,
        Callback = function(State)
            _G.WebhookSendHeartSpawn = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.heartgot", {
        Title = T("webhook.send.heartgot"),
        Description = "",
        Default = _G.WebhookSendHeartGot,
        Callback = function(State)
            _G.WebhookSendHeartGot = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("wh.lowplayers", {
        Title = T("wh.lowplayers"),
        Description = T("wh.lowplayers.desc"),
        Default = _G.WebhookSendLowPlayers,
        Callback = function(State)
            _G.WebhookSendLowPlayers = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.heartgain", {
        Title = T("webhook.send.heartgain"),
        Description = "",
        Default = _G.WebhookSendHeartGain,
        Callback = function(State)
            _G.WebhookSendHeartGain = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.scrollgain", {
        Title = T("webhook.send.scrollgain"),
        Description = "",
        Default = _G.WebhookSendScrollGain,
        Callback = function(State)
            _G.WebhookSendScrollGain = State
            SaveConfig()
        end,
    })
    Tabs.Webhook:AddToggle("webhook.send.fruit", {
        Title = T("webhook.send.fruit"),
        Default = _G.WebhookSendFruit,
        Callback = function(state)
            _G.WebhookSendFruit = state and true or false
            SaveConfig()
        end,
    })
    do
        local seen = setmetatable({}, {__mode = "k"})
        local queue, catalog, retryAt, working = {}, nil, 0, false
        local function fruitKey(name)
            local key = tostring(name):lower():gsub("fruit", ""):gsub("[%s_%-]", "")
            local half = #key / 2
            if half == math.floor(half) and key:sub(1, half) == key:sub(half + 1) then
                key = key:sub(1, half)
            end
            return key
        end
        local function rarity(name, attribute)
            local label = tostring(attribute or ""):lower()
            if label == "legendary" then return "Legendary", 0xFF69B4 end
            if label == "mythical" then return "Mythical", 0xFF3030 end
            if not catalog and os.clock() >= retryAt then
                retryAt = os.clock() + 60
                local comm = FruitCommF()
                local ok, data = pcall(function() return comm and comm:InvokeServer("GetFruits") end)
                if ok and type(data) == "table" and next(data) then catalog = data end
            end
            for _, entry in pairs(catalog or {}) do
                if type(entry) == "table" and fruitKey(entry.Name) == fruitKey(name) then
                    local tier = type(entry.Rarity) == "string" and entry.Rarity:lower() or ""
                    local price = tonumber(entry.Price)
                    if tier == "mythical" or (tier == "" and price and price >= 2500000) then
                        return "Mythical", 0xFF3030
                    elseif tier == "legendary" or (tier == "" and price and price >= 1000000 and price < 2500000) then
                        return "Legendary", 0xFF69B4
                    end
                end
            end
        end
        local function acquired(tool)
            if not tool:IsA("Tool") or seen[tool] or not tool.Name:find("Fruit", 1, true) then return end
            seen[tool] = true
            if not _G.WebhookSendFruit or not _G.WebhookURL or _G.WebhookURL == "" then return end
            queue[#queue + 1] = {name = tool:GetAttribute("OriginalName") or tool.Name,
                rarity = tool:GetAttribute("Rarity")}
            if working then return end
            working = true
            task.spawn(function()
                while #queue > 0 do
                    local item = table.remove(queue, 1)
                    local tier, color = rarity(item.name, item.rarity)
                    if tier and _G.WebhookSendFruit then
                        while WebhookSendLock do task.wait(0.15) end
                        if _G.WebhookSendFruit then
                            SendWebhookUI(item.name .. " (" .. tier .. ")", T("webhook.send.fruit"), false, color)
                            while WebhookSendLock do task.wait(0.15) end
                        end
                    end
                end
                working = false
            end)
        end
        local function watch(container, initial)
            if not container then return end
            if initial then
                for _, tool in ipairs(container:GetChildren()) do seen[tool] = true end
            end
            container.ChildAdded:Connect(acquired)
            if not initial then
                for _, tool in ipairs(container:GetChildren()) do acquired(tool) end
            end
        end
        watch(LocalPlayer:FindFirstChildOfClass("Backpack"), true)
        watch(LocalPlayer.Character, true)
        LocalPlayer.ChildAdded:Connect(function(child)
            if child:IsA("Backpack") then watch(child, false) end
        end)
        LocalPlayer.CharacterAdded:Connect(function(character) watch(character, false) end)
    end
    local SendNowButton = Tabs.Webhook:AddButton({
        Title = T("webhook.send.now"),
        Callback = function()
            pcall(function()
                SendWebhookUI(BuildProgressMsg(), T("wh.title.manual"))
            end)
        end,
    })
    ButtonKeys[#ButtonKeys + 1] = { element = SendNowButton, key = "webhook.send.now" }
    task.spawn(function()
        while task.wait(1) do
            pcall(function()
                if _G.AutoWebhook then
                    WebhookStatusPara:SetDesc(T("webhook.sending"))
                else
                    WebhookStatusPara:SetDesc(T("webhook.off"))
                end
            end)
        end
    end)
    task.spawn(function()
        while true do
            task.wait(_G.WebhookInterval or 60)
            if _G.AutoWebhook and _G.WebhookSendProgress
                and _G.WebhookURL and _G.WebhookURL ~= "" then
                pcall(function()
                    SendWebhookUI(BuildProgressMsg(), T("wh.title.progress"))
                end)
            end
        end
    end)
    do
        local ENCHANT_TARGET = Vector3.new(-15906.6494, 483.391998, 945.215027)
        local ENCHANT_SCROLL = "Mythical Scroll"
        local EnchantView = { Dismissed = false, Serial = 0, Rolls = 0, Status = "", HasRead = false,
            Checked = false, Hit = false, Reading = false, NeedsRefresh = false, ReadEpoch = 0 }
        _G.RJR_EnchantViewer = EnchantView
        local EnchantArmedHeart = nil
        local EnchantRunning = false
        local EnchantPending = false
        local EnchantRetryAt = 0
        local EnchantRunToken = 0
        local EnchantWebhookQueue = {}
        local EnchantWebhookWorker = false
        local ENCHANT_MAX_TELEPORT_TRIES = 8
        local ENCHANT_MAX_CHECK_FAILS = 6
        local ENCHANT_MAX_ROLL_FAILS = 5
        local ENCHANT_MAX_WEAPON_WAITS = 12
        local ENCHANT_LOCK_TIMEOUT = 240
        local EnchantLockAt = 0
        local EnchantBeatAt = 0
        local EnchantTr
        do
            local Static = {
                ["未读取到附魔"] = { en = "No enchant read", es = "No se leyó ningún encantamiento", th = "อ่านค่าการเสริมพลังไม่ได้" },
                ["没有可用神话卷轴，跳过本轮并归还主流程；等待卷轴可用"] = { en = "No Mythical Scroll available: skipping this round and returning control to the main flow; waiting for scrolls", es = "No hay pergaminos míticos disponibles: omito esta ronda y devuelvo el control al flujo principal; esperando pergaminos", th = "ไม่มีม้วนเทพนิยายที่ใช้ได้: ข้ามรอบนี้และคืนการควบคุมให้งานหลัก; รอม้วน" },
                ["所选武器未升级，跳过自动附魔；等待武器可附魔"] = { en = "The selected weapon is not upgraded: skipping auto enchant; waiting until it can be enchanted", es = "El arma seleccionada no está mejorada: omito el encantamiento automático; esperando a que se pueda encantar", th = "อาวุธที่เลือกยังไม่ได้อัปเกรด: ข้ามการเสริมพลังอัตโนมัติ; รอจนกว่าจะเสริมพลังได้" },
                ["读取不到武器附魔数据"] = { en = "Could not read the weapon's enchant data", es = "No se pudieron leer los datos de encantamiento del arma", th = "อ่านข้อมูลการเสริมพลังของอาวุธไม่ได้" },
                ["等待主流程完成当前步骤并暂停"] = { en = "Waiting for the main flow to finish its current step and pause", es = "Esperando a que el flujo principal termine el paso actual y se pause", th = "รอให้งานหลักทำขั้นตอนปัจจุบันให้เสร็จแล้วหยุดชั่วคราว" },
                ["附魔本轮已完成，返回船只/买船点后恢复主流程"] = { en = "Enchant round finished: returning to the boat or boat dealer, then resuming the main flow", es = "Ronda de encantamiento terminada: vuelvo al barco o al vendedor de barcos y reanudo el flujo principal", th = "เสริมพลังรอบนี้เสร็จแล้ว: กลับไปที่เรือหรือคนขายเรือ แล้วทำงานหลักต่อ" },
                ["附魔本轮已完成，返程未确认；释放导航由主流程继续"] = { en = "Enchant round finished, return not confirmed; releasing navigation to the main flow", es = "Ronda de encantamiento terminada, regreso sin confirmar; libero la navegación para el flujo principal", th = "เสริมพลังรอบนี้เสร็จแล้ว แต่ยืนยันการกลับไม่ได้; ปล่อยการนำทางให้งานหลักทำต่อ" },
                ["神话卷轴已用完，已归还主流程；等待重新达到10张卷轴及下一颗心脏"] = { en = "Mythical Scrolls used up, control returned to the main flow; waiting for 10 scrolls again and the next heart", es = "Pergaminos míticos agotados, control devuelto al flujo principal; esperando volver a tener 10 pergaminos y el siguiente corazón", th = "ม้วนเทพนิยายหมดแล้ว คืนการควบคุมให้งานหลัก; รอให้ครบ 10 ม้วนอีกครั้งและหัวใจดวงถัดไป" },
                ["武器或目标已更改，点击刷新武器重新读取"] = { en = "Weapon or target changed; press Refresh Weapon List to read it again", es = "Cambió el arma o el objetivo; pulsa Actualizar lista de armas para volver a leer", th = "เปลี่ยนอาวุธหรือเป้าหมายแล้ว กดรีเฟรชรายการอาวุธเพื่ออ่านใหม่" },
                ["点击刷新武器重新读取当前附魔"] = { en = "Press Refresh Weapon List to read the current enchant", es = "Pulsa Actualizar lista de armas para leer el encantamiento actual", th = "กดรีเฟรชรายการอาวุธเพื่ออ่านการเสริมพลังปัจจุบัน" },
                ["已有目标附魔，点击刷新武器重新读取"] = { en = "Target enchant already present; press Refresh Weapon List to read it again", es = "Ya tiene un encantamiento objetivo; pulsa Actualizar lista de armas para volver a leer", th = "มีการเสริมพลังเป้าหมายแล้ว กดรีเฟรชรายการอาวุธเพื่ออ่านใหม่" },
                ["正在读取所选武器的当前附魔"] = { en = "Reading the selected weapon's current enchant", es = "Leyendo el encantamiento actual del arma seleccionada", th = "กำลังอ่านการเสริมพลังปัจจุบันของอาวุธที่เลือก" },
                ["未找到所选武器"] = { en = "Selected weapon not found", es = "No se encontró el arma seleccionada", th = "ไม่พบอาวุธที่เลือก" },
                ["附魔条件暂不可读取，稍后重新检查"] = { en = "Enchant requirements can't be read right now; checking again later", es = "Ahora no se pueden leer los requisitos de encantamiento; lo compruebo más tarde", th = "ยังอ่านเงื่อนไขการเสริมพลังไม่ได้ จะตรวจอีกครั้งภายหลัง" },
                ["读取当前附魔失败，点击刷新武器重试"] = { en = "Failed to read the current enchant; press Refresh Weapon List to retry", es = "No se pudo leer el encantamiento actual; pulsa Actualizar lista de armas para reintentar", th = "อ่านการเสริมพลังปัจจุบันไม่สำเร็จ กดรีเฟรชรายการอาวุธเพื่อลองใหม่" },
                ["未命中目标，本轮附魔待继续"] = { en = "Target not hit; this enchant round will continue", es = "No salió el objetivo; esta ronda de encantamiento continuará", th = "ยังไม่ได้เป้าหมาย การเสริมพลังรอบนี้จะทำต่อ" },
                ["未命中目标；等待10个神话卷轴及下一颗心脏"] = { en = "Target not hit; waiting for 10 Mythical Scrolls and the next heart", es = "No salió el objetivo; esperando 10 pergaminos míticos y el siguiente corazón", th = "ยังไม่ได้เป้าหมาย; รอม้วนเทพนิยาย 10 ม้วนและหัวใจดวงถัดไป" },
                ["出发前读取武器失败"] = { en = "Failed to read the weapon before leaving", es = "No se pudo leer el arma antes de salir", th = "อ่านข้อมูลอาวุธก่อนออกเดินทางไม่สำเร็จ" },
                ["主流程尚未完成暂停交接"] = { en = "The main flow has not finished handing over control", es = "El flujo principal aún no ha cedido el control", th = "งานหลักยังส่งต่อการควบคุมไม่เสร็จ" },
                ["请先选择至少一个目标附魔"] = { en = "Select at least one target enchant first", es = "Primero elige al menos un encantamiento objetivo", th = "เลือกการเสริมพลังเป้าหมายอย่างน้อยหนึ่งอย่างก่อน" },
                ["心脏已结算，前往龙爪贤者"] = { en = "Heart counted, heading to the enchant NPC", es = "Corazón contabilizado, voy al NPC de encantamiento", th = "นับหัวใจแล้ว กำลังไปหา NPC เสริมพลัง" },
                ["附魔 remote 不可用"] = { en = "Enchant remote unavailable", es = "El remote de encantamiento no está disponible", th = "ใช้รีโมตเสริมพลังไม่ได้" },
                ["读取卷轴库存失败"] = { en = "Failed to read the scroll inventory", es = "No se pudo leer el inventario de pergaminos", th = "อ่านจำนวนม้วนในคลังไม่สำเร็จ" },
                ["无法确认卷轴是否耗尽"] = { en = "Could not confirm whether the scrolls are used up", es = "No se pudo confirmar si se agotaron los pergaminos", th = "ยืนยันไม่ได้ว่าม้วนหมดหรือยัง" },
                ["附魔连续失败（卷轴未消耗）"] = { en = "Enchanting failed repeatedly (no scroll consumed)", es = "El encantamiento falló varias veces (no se gastó ningún pergamino)", th = "เสริมพลังล้มเหลวติดกัน (ม้วนไม่ถูกใช้)" },
                ["已持有10个神话卷轴，等待下一颗心脏"] = { en = "Holding 10 Mythical Scrolls, waiting for the next heart", es = "Tienes 10 pergaminos míticos, esperando el siguiente corazón", th = "มีม้วนเทพนิยายครบ 10 ม้วนแล้ว รอหัวใจดวงถัดไป" },
                ["等待神话卷轴达到10个"] = { en = "Waiting for 10 Mythical Scrolls", es = "Esperando a tener 10 pergaminos míticos", th = "รอให้ม้วนเทพนิยายครบ 10 ม้วน" },
            }
            local Patterns = {
                { zh = "{1}；保留本轮，30秒后重试", en = "{1}; keeping this round, retrying in 30s", es = "{1}; conservo esta ronda, reintento en 30 s", th = "{1}; เก็บรอบนี้ไว้ ลองใหม่ใน 30 วินาที" },
                { zh = "{1}；本轮待完成", en = "{1}; this round is still pending", es = "{1}; esta ronda queda pendiente", th = "{1}; รอบนี้ยังค้างอยู่" },
                { zh = "已有目标附魔（{1}）；自动附魔暂停判定，点击刷新武器重新读取", en = "Target enchant already present ({1}); auto enchant paused, press Refresh Weapon List to read again", es = "Ya tiene un encantamiento objetivo ({1}); encantamiento automático en pausa, pulsa Actualizar lista de armas para volver a leer", th = "มีการเสริมพลังเป้าหมายแล้ว ({1}); หยุดเสริมพลังอัตโนมัติ กดรีเฟรชรายการอาวุธเพื่ออ่านใหม่" },
                { zh = "所选武器 Grade {1}，神话卷轴需要 Grade ≥ {2}；等待武器可附魔", en = "The selected weapon is Grade {1}, but a Mythical Scroll needs Grade ≥ {2}; waiting until it can be enchanted", es = "El arma seleccionada es Grade {1} y el pergamino mítico necesita Grade ≥ {2}; esperando a que se pueda encantar", th = "อาวุธที่เลือกเป็น Grade {1} แต่ม้วนเทพนิยายต้องใช้ Grade ≥ {2}; รอจนกว่าจะเสริมพลังได้" },
                { zh = "{1} 需要武器的 Grade ≥ {2}（当前 {3}），用了会毁武器", en = "{1} needs weapon Grade ≥ {2} (currently {3}); using it would ruin the weapon", es = "{1} necesita que el arma sea Grade ≥ {2} (ahora {3}); usarlo arruinaría el arma", th = "{1} ต้องใช้อาวุธ Grade ≥ {2} (ตอนนี้ {3}) ถ้าใช้จะทำให้อาวุธเสีย" },
                { zh = "到不了龙爪贤者（{1} 次）", en = "Could not reach the enchant NPC ({1} tries)", es = "No pude llegar al NPC de encantamiento ({1} intentos)", th = "ไปไม่ถึง NPC เสริมพลัง ({1} ครั้ง)" },
                { zh = "前往龙爪贤者失败，稍后重试 ({1}/{2})", en = "Failed to reach the enchant NPC, retrying soon ({1}/{2})", es = "No pude llegar al NPC de encantamiento, reintento pronto ({1}/{2})", th = "ไปหา NPC เสริมพลังไม่สำเร็จ จะลองใหม่ ({1}/{2})" },
                { zh = "未找到所选武器，等待武器可用 ({1}/{2})", en = "Selected weapon not found, waiting for it ({1}/{2})", es = "No se encontró el arma seleccionada, esperando a que esté disponible ({1}/{2})", th = "ไม่พบอาวุธที่เลือก กำลังรอ ({1}/{2})" },
                { zh = "未找到所选武器（{1}）", en = "Selected weapon not found ({1})", es = "No se encontró el arma seleccionada ({1})", th = "ไม่พบอาวุธที่เลือก ({1})" },
                { zh = "读取武器附魔数据失败（{1} 次）", en = "Failed to read the weapon's enchant data ({1} times)", es = "No se pudieron leer los datos de encantamiento del arma ({1} veces)", th = "อ่านข้อมูลการเสริมพลังของอาวุธไม่สำเร็จ ({1} ครั้ง)" },
                { zh = "读取武器附魔失败，重试中 ({1}/{2})", en = "Failed to read the weapon's enchant, retrying ({1}/{2})", es = "No se pudo leer el encantamiento del arma, reintentando ({1}/{2})", th = "อ่านการเสริมพลังของอาวุธไม่สำเร็จ กำลังลองใหม่ ({1}/{2})" },
                { zh = "正在使用神话卷轴附魔 {1}", en = "Enchanting {1} with a Mythical Scroll", es = "Encantando {1} con un pergamino mítico", th = "กำลังเสริมพลัง {1} ด้วยม้วนเทพนิยาย" },
                { zh = "附魔请求返回错误: {1}; {2}", en = "Enchant request returned an error: {1}; {2}", es = "La solicitud de encantamiento devolvió un error: {1}; {2}", th = "คำขอเสริมพลังส่งข้อผิดพลาดกลับมา: {1}; {2}" },
                { zh = "附魔请求失败且卷轴未消耗，稍后重试 ({1}/{2})", en = "Enchant request failed and no scroll was consumed, retrying soon ({1}/{2})", es = "La solicitud falló y no se gastó el pergamino, reintento pronto ({1}/{2})", th = "คำขอเสริมพลังล้มเหลวและม้วนไม่ถูกใช้ จะลองใหม่ ({1}/{2})" },
                { zh = "服务器尚未确认消耗卷轴，稍后重试 ({1}/{2})", en = "The server has not confirmed the scroll was consumed, retrying soon ({1}/{2})", es = "El servidor aún no confirmó el gasto del pergamino, reintento pronto ({1}/{2})", th = "เซิร์ฟเวอร์ยังไม่ยืนยันว่าใช้ม้วนแล้ว จะลองใหม่ ({1}/{2})" },
                { zh = "附魔流程出错: {1}", en = "Enchant flow error: {1}", es = "Error en el encantamiento: {1}", th = "ขั้นตอนเสริมพลังผิดพลาด: {1}" },
                { zh = "附魔流程超时（{1} 秒无进展）", en = "Enchant flow timed out (no progress for {1}s)", es = "El encantamiento agotó el tiempo ({1} s sin avances)", th = "ขั้นตอนเสริมพลังหมดเวลา (ไม่มีความคืบหน้า {1} วินาที)" },
                { zh = "导航正被占用（{1}）", en = "Navigation is busy ({1})", es = "La navegación está ocupada ({1})", th = "การนำทางกำลังถูกใช้งาน ({1})" },
                { zh = "没有{1}", en = "No {1}", es = "No tienes {1}", th = "ไม่มี {1}" },
            }
            local function Esc(s)
                return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
            end
            for _, item in ipairs(Patterns) do
                local parts, i = {}, 1
                while true do
                    local a, b = item.zh:find("{%d+}", i)
                    if not a then
                        parts[#parts + 1] = item.zh:sub(i)
                        break
                    end
                    parts[#parts + 1] = item.zh:sub(i, a - 1)
                    i = b + 1
                end
                local pat = "^" .. Esc(parts[1])
                for k = 2, #parts do
                    pat = pat .. "(.-)" .. Esc(parts[k])
                end
                item.pat = pat .. "$"
            end
            EnchantTr = function(text, depth)
                if type(text) ~= "string" or text == "" then
                    return text
                end
                local code = (_G.RJR_LanguageCode and _G.RJR_LanguageCode()) or "en"
                if code == "zh" then
                    return text
                end
                local entry = Static[text]
                if entry then
                    return entry[code] or entry.en
                end
                depth = depth or 0
                if depth > 3 then
                    return text
                end
                for _, item in ipairs(Patterns) do
                    local caps = { text:match(item.pat) }
                    if caps[1] ~= nil then
                        local out = item[code] or item.en
                        for k = 1, #caps do
                            local v = EnchantTr(caps[k], depth + 1)
                            out = out:gsub("{" .. k .. "}", function()
                                return v
                            end)
                        end
                        return out
                    end
                end
                return text
            end
        end
        EnchantView.Tr = EnchantTr
        local function SetEnchantStatus(text)
            EnchantView.Status = tostring(text)
            if EnchantView.Refresh then pcall(EnchantView.Refresh) end
            pcall(function()
                if _G.RJR_EnchantStatusPara then
                    _G.RJR_EnchantStatusPara:SetDesc(EnchantTr(tostring(text)))
                end
            end)
        end
        local function SetBusy(state)
            pcall(function()
                local char = LocalPlayer.Character
                local busy = char and char:FindFirstChild("Busy")
                if busy then
                    busy.Value = state and true or false
                end
            end)
        end
        local function ReadEnchantInventory()
            local etc, progression = GetCraftData()
            if type(etc) ~= "table" or next(etc) == nil then
                return nil, nil, nil
            end
            local scrolls = CraftQualityList.Lookup(etc, "MythicalScroll") or 0
            local hearts = nil
            for key, value in pairs(etc) do
                if type(value) == "number" then
                    local name = tostring(key)
                    if name:find("Leviathan") and name:find("Heart") then
                        hearts = value
                        break
                    end
                end
            end
            EnchantView.Scrolls, EnchantView.Hearts = scrolls, hearts
            return scrolls, hearts, etc
        end
        local function WantedEnchantLookup()
            local wanted = {}
            for _, name in ipairs(_G.EnchantWanted or {}) do
                wanted[tostring(name):lower()] = true
            end
            if next(wanted) == nil and type(_G.EnchantWanted) == "table" then
                for name, enabled in pairs(_G.EnchantWanted) do
                    if type(name) == "string" and enabled then
                        wanted[name:lower()] = true
                    end
                end
            end
            wanted.reaper = true
            wanted["curse of the reaper"] = true
            return wanted
        end
        local function DescribeEnchantResult(modifiers)
            local parts, matched = {}, false
            local wanted = WantedEnchantLookup()
            for _, modifier in pairs(modifiers or {}) do
                if type(modifier) == "table" and modifier.Name then
                    local name = tostring(modifier.Name)
                    parts[#parts + 1] = name .. (modifier.Level and (" " .. tostring(modifier.Level)) or "")
                    if wanted[name:lower()] then
                        matched = true
                    end
                end
            end
            table.sort(parts)
            return (#parts > 0 and table.concat(parts, ", ") or "未读取到附魔"), matched
        end
        EnchantView.Dismissed = false

        	do
        local MaxLevels = {Agile=3, Beast=5, Deadly=5, Efficient=4, Elemental=5, Fortune=4, Lucky=4, Natural=5, Piercing=4, Sharp=6, Siphon=3, Vampiric=3}
		
        		local Colors = {
        			Background = Color3.fromRGB(12, 12, 16),
        			Stroke = Color3.fromRGB(40, 40, 50),
        			Text = Color3.fromRGB(235, 235, 240),
        			Muted = Color3.fromRGB(140, 140, 155),
        			Curse = Color3.fromRGB(255, 90, 90),
        			Blessing = Color3.fromRGB(110, 175, 255),
        			Unique = Color3.fromRGB(255, 200, 80),
        			Good = Color3.fromRGB(110, 230, 140),
        		}
        		local gui, title, subtitle, list, dragConn

        		local function Create(className, props, parent)
        			local instance = Instance.new(className)

        			for k, v in pairs(props) do
        				instance[k] = v
        			end

        			instance.Parent = parent

        			return instance
        		end

        		local function Build()
        			if gui and gui.Parent then
        				return true
        			end

        			local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

        			if not playerGui then
        				return false
        			end

        			local old = playerGui:FindFirstChild("RJR_EnchantView")

        			if old then
        				old:Destroy()
        			end

        			if dragConn then
        				dragConn:Disconnect()
        			end

        			gui = Create("ScreenGui", {
        				Name = "RJR_EnchantView",
        				ResetOnSpawn = false,
        				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        				Enabled = false,
        			}, playerGui)

        			local frame = Create("Frame", {
        				AutomaticSize = Enum.AutomaticSize.Y,
        				Size = UDim2.new(0, 210, 0, 0),
        				Position = UDim2.new(1, -226, 0.5, -60),
        				BackgroundColor3 = Colors.Background,
        				BackgroundTransparency = 0.15,
        				BorderSizePixel = 0,
        				Active = true,
        			}, gui)

        			Create("UICorner", { CornerRadius = UDim.new(0, 8) }, frame)
        			Create("UIStroke", { Color = Colors.Stroke, Thickness = 1, Transparency = 0.3 }, frame)
        			Create("UIPadding", {
        				PaddingTop = UDim.new(0, 8),
        				PaddingBottom = UDim.new(0, 8),
        				PaddingLeft = UDim.new(0, 10),
        				PaddingRight = UDim.new(0, 8),
        			}, frame)
        			Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, frame)

        			local header = Create("Frame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1 }, frame)

        			title = Create("TextLabel", {
        				Size = UDim2.new(1, -20, 1, 0),
        				BackgroundTransparency = 1,
        				Font = Enum.Font.GothamBold,
        				TextSize = 13,
        				TextColor3 = Colors.Text,
        				TextXAlignment = Enum.TextXAlignment.Left,
        				TextTruncate = Enum.TextTruncate.AtEnd,
        				Text = "",
        			}, header)

        			local close = Create("TextButton", {
        				AnchorPoint = Vector2.new(1, 0),
        				Position = UDim2.new(1, 0, 0, 0),
        				Size = UDim2.new(0, 16, 0, 16),
        				BackgroundTransparency = 1,
        				Font = Enum.Font.GothamBold,
        				TextSize = 12,
        				TextColor3 = Colors.Muted,
        				Text = "X",
        			}, header)

        			close.MouseButton1Click:Connect(function()
        				EnchantView.Dismissed = true
        				gui.Enabled = false
        			end)

        			subtitle = Create("TextLabel", {
        				LayoutOrder = 2,
        				Size = UDim2.new(1, 0, 0, 0),
        					AutomaticSize = Enum.AutomaticSize.Y,
        					TextWrapped = true,
        				BackgroundTransparency = 1,
        				Font = Enum.Font.GothamMedium,
        				TextSize = 11,
        				TextColor3 = Colors.Muted,
        				TextXAlignment = Enum.TextXAlignment.Left,
				
        				Text = "",
        			}, frame)

        			Create("Frame", { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Colors.Stroke, BorderSizePixel = 0 }, frame)

        			list = Create("Frame", {
        				LayoutOrder = 4,
        				AutomaticSize = Enum.AutomaticSize.Y,
        				Size = UDim2.new(1, 0, 0, 0),
        				BackgroundTransparency = 1,
        			}, frame)

        			Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }, list)

        			local dragging, dragStart, startPos

        			frame.InputBegan:Connect(function(input)
        				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        					dragging, dragStart, startPos = true, input.Position, frame.Position

        					input.Changed:Connect(function()
        						if input.UserInputState == Enum.UserInputState.End then
        							dragging = false
        						end
        					end)
        				end
        			end)

        			dragConn = InputService.InputChanged:Connect(function(input)
        				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        					local delta = input.Position - dragStart
        					frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        				end
        			end)

        			return true
        		end

        		local function AddRow(order, name, tag, color, matched)
        			local row = Create("Frame", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1 }, list)

        			if matched then
        				Create("Frame", {
        					Position = UDim2.new(0, 0, 0.5, -5),
        					Size = UDim2.new(0, 2, 0, 10),
        					BackgroundColor3 = Colors.Good,
        					BorderSizePixel = 0,
        				}, row)
        			end

        			Create("TextLabel", {
        				Position = UDim2.new(0, 7, 0, 0),
        				Size = UDim2.new(1, -67, 1, 0),
        				BackgroundTransparency = 1,
        				Font = Enum.Font.GothamMedium,
        				TextSize = 12,
        				TextColor3 = color,
        				TextXAlignment = Enum.TextXAlignment.Left,
        				TextTruncate = Enum.TextTruncate.AtEnd,
        				Text = name,
        			}, row)

        			Create("TextLabel", {
        				AnchorPoint = Vector2.new(1, 0),
        				Position = UDim2.new(1, 0, 0, 0),
        				Size = UDim2.new(0, 60, 1, 0),
        				BackgroundTransparency = 1,
        				Font = Enum.Font.GothamBold,
        				TextSize = 10,
        				TextColor3 = color,
        				TextTransparency = 0.2,
        				TextXAlignment = Enum.TextXAlignment.Right,
        				Text = tag,
        			}, row)
        		end

        		EnchantView.Update = function(weaponName, mods, note)
        			if EnchantView.Dismissed or not Build() then
        				return
        			end

        			title.Text = weaponName
        			subtitle.Text = note or ""

        			for _, child in ipairs(list:GetChildren()) do
        				if child:IsA("Frame") then
        					child:Destroy()
        				end
        			end

        			local rules = WantedEnchantLookup()
        			local entries = {}

        			for _, mod in pairs(mods or {}) do
        					if type(mod) ~= "table" or not mod.Name then continue end
        					local name = tostring(mod.Name)
        				local entry = { Name = name }

        				if mod.Curse then
        					entry.Rank, entry.Color, entry.Tag = 4, Colors.Curse, "CURSE"
        				elseif mod.Blessing then
        					entry.Rank, entry.Color, entry.Tag, entry.Matched = 1, Colors.Blessing, "BLESSING", rules[name:lower()]
        				elseif mod.Unique then
        					entry.Rank, entry.Color, entry.Tag, entry.Matched = 2, Colors.Unique, "UNIQUE", rules[name:lower()]
        				else
        					local level, max = tonumber(mod.Level) or 0, MaxLevels[name]

        					entry.Rank = 3
        					entry.Tag = max and (tostring(level) .. "/" .. tostring(max)) or ("Lv " .. tostring(level))
        					entry.Color = (max and level >= max) and Colors.Good or Colors.Text
        					entry.Matched = rules[name:lower()] == true
        				end

        				table.insert(entries, entry)
        			end

        			table.sort(entries, function(a, b)
        				if a.Rank ~= b.Rank then
        					return a.Rank < b.Rank
        				end

        				return a.Name < b.Name
        			end)

        			if #entries == 0 then
        				AddRow(1, EnchantView.HasRead and "No enchants" or "Not read yet", "", Colors.Muted)
        			end

        			for i, entry in ipairs(entries) do
        				AddRow(i, entry.Name, entry.Tag, entry.Color, entry.Matched)
        			end

        			gui.Enabled = true
        		end

        		EnchantView.Hide = function()
        			if gui then
        				gui.Enabled = false
        			end
        		end
        	end

        EnchantView.Note = function()
            return "Mythical Scroll: " .. tostring(EnchantView.Scrolls or "?")
                .. " | #" .. tostring(EnchantView.Rolls) .. "\n"
                .. (EnchantView.LastOutcome and (EnchantTr(EnchantView.LastOutcome) .. "\n") or "") .. EnchantTr(EnchantView.Status)
        end
        EnchantView.Show = function(weaponName, modifiers)
            EnchantView.Serial += 1
            EnchantView.Weapon, EnchantView.Modifiers, EnchantView.HasRead = weaponName, modifiers or {}, true
            EnchantView.Update(weaponName, EnchantView.Modifiers, EnchantView.Note())
        end
        EnchantView.Refresh = function()
            local selected = tostring(_G.EnchantWeaponName or "")
            if selected ~= EnchantView.Weapon then
                EnchantView.Weapon, EnchantView.Modifiers, EnchantView.HasRead = selected, {}, false
            end
            EnchantView.Update(selected ~= "" and selected or "Auto Enchant", EnchantView.Modifiers or {}, EnchantView.Note())
        end
        local function FindEnchantWeapon()
            local wantedName = tostring(_G.EnchantWeaponName or "")
            local wantedType = (_G.EnchantWeaponType == "Gun") and "Gun" or "Sword"
            local containers = {}
            if LocalPlayer.Character then table.insert(containers, LocalPlayer.Character) end
            local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
            if backpack then table.insert(containers, backpack) end
            for _, container in ipairs(containers) do
                for _, item in ipairs(container:GetChildren()) do
                    if item:IsA("Tool") and item.Name == wantedName
                        and item:GetAttribute("WeaponType") == wantedType then
                        return item
                    end
                end
            end
            return nil
        end
        local function EnchantEligibilityIssue(info)
            if type(info) ~= "table" then return nil end
            local grade = tonumber(info.Upgrades)
            local entry = type(info.Scrolls) == "table" and info.Scrolls[ENCHANT_SCROLL] or nil
            local need = type(entry) == "table" and tonumber(entry[3]) or nil
            local available = type(entry) == "table" and tonumber(entry[1]) or nil
            if available then EnchantView.Scrolls = available end
            if type(info.Scrolls) == "table" and (entry == nil or (available and available <= 0)) then
                EnchantView.Scrolls = 0
                return "没有可用神话卷轴，跳过本轮并归还主流程；等待卷轴可用"
            end
            if grade and grade <= 0 then
                return "所选武器未升级，跳过自动附魔；等待武器可附魔"
            end
            if grade and need and grade < need then
                return "所选武器 Grade " .. tostring(grade) .. "，神话卷轴需要 Grade ≥ "
                    .. tostring(need) .. "；等待武器可附魔"
            end
        end
        local function EnchantCanUseScroll(info, scrollName)
            if type(info) ~= "table" then
                return false, "读取不到武器附魔数据"
            end
            local entry = type(info.Scrolls) == "table" and info.Scrolls[scrollName] or nil
            if type(entry) ~= "table" then
                local inventory = tonumber((ReadEnchantInventory()))
                if inventory and inventory > 0 then
                    return true
                end
                return false, "没有" .. tostring(scrollName)
            end
            local count = tonumber(entry[1]) or 0
            local need = tonumber(entry[3]) or 0
            local grade = tonumber(info.Upgrades) or 0
            if count <= 0 then
                return false, "没有" .. tostring(scrollName)
            end
            if need > grade then
                return false, tostring(scrollName) .. " 需要武器的 Grade ≥ "
                    .. tostring(need) .. "（当前 " .. tostring(grade) .. "），用了会毁武器"
            end
            return true
        end
        local function InvokeEnchantAction(flags, enchantRemote, commF, action, tool, scroll)
            if flags and flags.ENCHANT_USES_NEW_SERVICE and enchantRemote then
                if scroll ~= nil then
                    return enchantRemote:InvokeServer(action, tool, scroll)
                end
                return enchantRemote:InvokeServer(action, tool)
            end
            if not commF then
                error("Enchant remote unavailable")
            end
            if scroll ~= nil then
                return commF:InvokeServer("EnchantItem", action, tool, scroll)
            end
            return commF:InvokeServer("EnchantItem", action, tool)
        end
        local function ReadEnchantWeaponInfo(tool)
            local flags = require(RS.Modules.Flags)
            local net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
            local enchantRemote = net and net:FindFirstChild("RF/EnchantInvoke")
            if not enchantRemote and net then enchantRemote = net:WaitForChild("RF/EnchantInvoke", 10) end
            local remotes = RS:FindFirstChild("Remotes")
            local commF = remotes and remotes:FindFirstChild("CommF_")
            return InvokeEnchantAction(flags, enchantRemote, commF, "Check", tool)
        end
        local function SendEnchantWebhook(weaponName, scrollName, resultText, hit, modifiers)
            if not (_G.WebhookSendEnchantResult and _G.WebhookURL and _G.WebhookURL ~= "") then return end
            local main, minor = {}, {}
            for _, modifier in pairs(modifiers or {}) do
                if type(modifier) == "table" and modifier.Name then
                    local name = tostring(modifier.Name)
                    local label = name .. (modifier.Level and (" " .. tostring(modifier.Level)) or "")
                    if modifier.Curse then
                        main[#main + 1] = "**CURSE** " .. label
                    elseif modifier.Blessing then
                        main[#main + 1] = "**BLESSING** " .. label
                    elseif modifier.Unique then
                        main[#main + 1] = "**UNIQUE** " .. label
                    else
                        minor[#minor + 1] = label
                    end
                end
            end
            table.sort(main)
            table.sort(minor)
            local headline = #main > 0 and table.concat(main, " · ")
                or (type(modifiers) == "table" and "—" or EnchantTr(tostring(resultText)))
            local colors = {burning=0xFF8C00, rot=0x32CD32, storm=0x153E90,
                frozen=0x87CEFA, reaper=0xE53935, thief=0x9B59B6}
            local color = 0xB388FF
            for word in tostring(resultText):lower():gmatch("%a+") do
                if colors[word] then color = colors[word]; break end
            end
            EnchantWebhookQueue[#EnchantWebhookQueue + 1] = {
                color = color,
                details = #minor > 0 and table.concat(minor, " · ") or nil,
                content = T("wh.enchant.weapon") .. ": " .. tostring(weaponName)
                .. "\n" .. T("wh.enchant.scroll") .. ": " .. tostring(scrollName)
                .. "\n" .. T("wh.enchant.result") .. ": " .. headline
                .. "\n" .. T("wh.enchant.hit") .. ": " .. T(hit and "wh.enchant.yes" or "wh.enchant.no")
            }
            if EnchantWebhookWorker then return end
            EnchantWebhookWorker = true
            task.spawn(function()
                while #EnchantWebhookQueue > 0 do
                    while WebhookSendLock do task.wait(0.15) end
                    local content = table.remove(EnchantWebhookQueue, 1)
                    SendWebhookUI(content.content, T("wh.title.enchant"), false, content.color, content.details)
                    while WebhookSendLock do task.wait(0.15) end
                    task.wait(0.15)
                end
                EnchantWebhookWorker = false
            end)
        end
        local function TakeEnchantControl(token)
            local currentChar = select(1, GetCharacterParts())
            if EnchantHandoff.claimed and currentChar ~= EnchantHandoff.character then
                EnchantHandoff.claimed = false
            end
            if not EnchantHandoff.claimed then
                EnchantHandoff.requested = true
                local deadline = os.clock() + 300
                while _G.AutoEnchantOnHeart and token == EnchantRunToken and _G.AutoLeviathanFull do
                    local role = (_G.Mode == "Capitán") and "captain" or "follower"
                    local running
                    if role == "captain" then running = CaptainRunning else running = FollowerRunning end
                    if EnchantHandoff.parked[role] or not running then break end
                    EnchantBeatAt = os.clock()
                    SetEnchantStatus("等待主流程完成当前步骤并暂停")
                    if os.clock() >= deadline then
                        EnchantHandoff.Release()
                        return false
                    end
                    task.wait(0.2)
                end
                if not _G.AutoEnchantOnHeart or token ~= EnchantRunToken then
                    EnchantHandoff.Release()
                    return false
                end
                local char, _, hum = GetCharacterParts()
                if not char or not hum or hum.Health <= 0 then
                    EnchantHandoff.Release()
                    return false
                end
                local seat = hum and hum.SeatPart
                local boat = seat
                while boat and not (boat.Parent and boat.Parent.Name == "Boats") do boat = boat.Parent end
                if not boat then
                    if _G.Mode == "Capitán" then boat = GetOwnBoat() else boat = GetCaptainBoat() end
                    seat = boat and boat:FindFirstChild("VehicleSeat")
                end
                EnchantHandoff.boat, EnchantHandoff.seat = boat, seat
                EnchantHandoff.character = char
                EnchantHandoff.claimed = true
            end
            if NavigationOwner ~= nil and NavigationOwner ~= "enchant" then
                EnchantHandoff.Release()
                return false
            end
            NavigationOwner = "enchant"
            EnchantLockAt, EnchantBeatAt = os.clock(), os.clock()
            if CurrentTween then pcall(function() CurrentTween:Cancel() end); CurrentTween = nil end
            ClearHover()
            return true
        end
        local function ReturnEnchantControl(token)
            if not EnchantHandoff.claimed or EnchantHandoff.returning then return end
            if not _G.AutoLeviathanFull or not _G.AutoEnchantOnHeart then return end
            local char, _, hum = GetCharacterParts()
            if char ~= EnchantHandoff.character or not hum or hum.Health <= 0 then return end
            EnchantHandoff.returning = true
            local savedSeat, savedBoat = EnchantHandoff.seat, EnchantHandoff.boat
            local function destination()
                if savedBoat and savedBoat.Parent and savedSeat and savedSeat.Parent
                    and savedSeat:IsDescendantOf(savedBoat) then
                    return savedSeat.CFrame + Vector3.new(0, 3, 0)
                end
                return BoatDealerCF
            end
            local arrived = false
            for attempt = 1, 3 do
                if token ~= EnchantRunToken or not _G.AutoEnchantOnHeart or not _G.AutoLeviathanFull then break end
                local currentChar, root, currentHum = GetCharacterParts()
                if currentChar ~= EnchantHandoff.character or not root or not currentHum or currentHum.Health <= 0 then break end
                EnchantBeatAt = os.clock()
                SetEnchantStatus("附魔本轮已完成，返回船只/买船点后恢复主流程")
                local ok = pcall(function()
                    _tp(destination, function()
                        EnchantBeatAt = os.clock()
                        return token ~= EnchantRunToken or not _G.AutoEnchantOnHeart or not _G.AutoLeviathanFull
                    end, true)
                end)
                local _, afterRoot = GetCharacterParts()
                local target = destination()
                arrived = ok and afterRoot and target and (afterRoot.Position - target.Position).Magnitude <= 40
                if arrived then break end
                task.wait(0.5)
            end
            EnchantHandoff.returning = false
            if token == EnchantRunToken and not arrived and _G.AutoLeviathanFull and _G.AutoEnchantOnHeart then
                SetEnchantStatus("附魔本轮已完成，返程未确认；释放导航由主流程继续")
            end
        end
        local function StopAutoEnchant(statusText)
            local token = EnchantRunToken
            SetBusy(false)
            if EnchantHandoff.claimed and _G.AutoEnchantOnHeart then
                pcall(ReturnEnchantControl, token)
            end
            if token ~= EnchantRunToken then return end
            EnchantPending = false
            EnchantRetryAt = 0
            EnchantArmedHeart = nil
            EnchantBeatAt = 0
            EnchantLockAt = 0
            SaveConfig()
            SetBusy(false)
            pcall(ClearHover)
            if NavigationOwner == "enchant" then
                NavigationOwner = nil
            end
            EnchantHandoff.Release()
            if statusText ~= nil then
                SetEnchantStatus(statusText)
            end
        end
        local function StopAutoEnchantOnHit(displayOnly)
            EnchantView.Checked, EnchantView.Hit, EnchantView.NeedsRefresh = true, true, false
            local resultText = DescribeEnchantResult(EnchantView.Modifiers)
            EnchantView.LastOutcome = "已有目标附魔（" .. resultText .. "）；自动附魔暂停判定，点击刷新武器重新读取"
            if displayOnly and not EnchantPending and NavigationOwner ~= "enchant" then
                EnchantArmedHeart = nil
                SetEnchantStatus(EnchantView.LastOutcome)
                return
            end
            StopAutoEnchant(EnchantView.LastOutcome)
        end
        local function StopAutoEnchantOnNoScroll()
            StopAutoEnchant("神话卷轴已用完，已归还主流程；等待重新达到10张卷轴及下一颗心脏")
        end
        local function PauseAutoEnchant(statusText)
            EnchantPending = true
            EnchantRetryAt = os.clock() + 30
            EnchantBeatAt = 0
            EnchantLockAt = 0
            SetBusy(false)
            pcall(ClearHover)
            if EnchantHandoff.claimed then
                NavigationOwner = "enchant"
            else
                EnchantHandoff.Release()
                if NavigationOwner == "enchant" then NavigationOwner = nil end
            end
            if statusText then SetEnchantStatus(statusText) end
        end
        local function SkipUnavailableEnchant(reason)
            EnchantView.EligibilityBlocked = true
            EnchantView.EligibilityRetryAt = os.clock() + 15
            StopAutoEnchant(reason)
        end
        EnchantView.CancelRead = function()
            EnchantView.ReadEpoch += 1
            EnchantView.Reading = false
        end
        EnchantView.SelectionChanged = function()
            EnchantView.CancelRead()
            EnchantView.Checked, EnchantView.Hit, EnchantView.NeedsRefresh = false, false, true
            EnchantView.EligibilityBlocked, EnchantView.EligibilityRetryAt = false, 0
            EnchantView.LastOutcome = nil
            SetEnchantStatus("武器或目标已更改，点击刷新武器重新读取")
        end
        EnchantView.ReadCurrent = function(force)
            if EnchantRunning then return end
            if not force and EnchantView.NeedsRefresh then
                SetEnchantStatus("点击刷新武器重新读取当前附魔")
                return
            end
            if not force and EnchantView.Hit then
                SetEnchantStatus(EnchantView.LastOutcome or "已有目标附魔，点击刷新武器重新读取")
                return
            end
            EnchantView.CancelRead()
            local epoch = EnchantView.ReadEpoch
            EnchantView.Reading, EnchantView.Checked = true, false
            SetEnchantStatus("正在读取所选武器的当前附魔")
            task.spawn(function()
                local tool = FindEnchantWeapon()
                local ok, info = pcall(function()
                    if not tool then error("未找到所选武器") end
                    return ReadEnchantWeaponInfo(tool)
                end)
                if epoch ~= EnchantView.ReadEpoch then return end
                EnchantView.Reading = false
                if not ok or type(info) ~= "table" or tool ~= FindEnchantWeapon() then
                    EnchantView.NeedsRefresh = not EnchantView.EligibilityBlocked
                    SetEnchantStatus(EnchantView.EligibilityBlocked and "附魔条件暂不可读取，稍后重新检查"
                        or "读取当前附魔失败，点击刷新武器重试")
                    return
                end
                EnchantView.Checked, EnchantView.NeedsRefresh = true, false
                pcall(EnchantView.Show, tool.Name, info.Modifiers)
                local _, hit = DescribeEnchantResult(info.Modifiers)
                EnchantView.Hit = hit
                local upgradeIssue = EnchantEligibilityIssue(info)
                EnchantView.EligibilityBlocked = not hit and upgradeIssue ~= nil
                EnchantView.EligibilityRetryAt = os.clock() + 15
                if hit then
                    StopAutoEnchantOnHit(true)
                elseif upgradeIssue then
                    EnchantArmedHeart = nil
                    SetEnchantStatus(upgradeIssue)
                else
                    EnchantView.LastOutcome = nil
                    SetEnchantStatus(EnchantPending and "未命中目标，本轮附魔待继续"
                        or "未命中目标；等待10个神话卷轴及下一颗心脏")
                end
            end)
        end
        local function RunEnchantAfterHeart(token)
            local function Cancelled()
                return not _G.AutoEnchantOnHeart or token ~= EnchantRunToken
            end
            local function StopAndReturn(statusText)
                if token ~= EnchantRunToken then return end
                if _G.AutoEnchantOnHeart then
                    PauseAutoEnchant(statusText)
                else
                    StopAutoEnchant(statusText)
                end
                EnchantRunning = false
            end

            local preflightTool = FindEnchantWeapon()
            local readOK, info = pcall(function()
                if not preflightTool then error("未找到所选武器") end
                return ReadEnchantWeaponInfo(preflightTool)
            end)
            if Cancelled() then return end
            if not readOK or type(info) ~= "table" or preflightTool ~= FindEnchantWeapon() then
                StopAndReturn("出发前读取武器失败；保留本轮，30秒后重试")
                return
            end
            local upgradeIssue = EnchantEligibilityIssue(info)
            if upgradeIssue then
                SkipUnavailableEnchant(upgradeIssue)
                EnchantRunning = false
                return
            end
            EnchantLockAt = os.clock()
            EnchantBeatAt = os.clock()
            if not TakeEnchantControl(token) then
                StopAndReturn("主流程尚未完成暂停交接；保留本轮，30秒后重试")
                return
            end
            if next(WantedEnchantLookup()) == nil then
                StopAndReturn("请先选择至少一个目标附魔；保留本轮，30秒后重试")
                return
            end
            SetEnchantStatus("心脏已结算，前往龙爪贤者")
            local arrived = false
            local tpTries = 0
            while not Cancelled() and not arrived and tpTries < ENCHANT_MAX_TELEPORT_TRIES do
                tpTries = tpTries + 1
                EnchantBeatAt = os.clock()
                local ok, result = pcall(function()
                    return _tp(ENCHANT_TARGET, function()
                        return not _G.AutoEnchantOnHeart or token ~= EnchantRunToken
                    end, true)
                end)
                local _, root = GetCharacterParts()
                arrived = ok and result and root and (root.Position - ENCHANT_TARGET).Magnitude <= 20
                if not arrived and not Cancelled() then
                    SetEnchantStatus("前往龙爪贤者失败，稍后重试 ("
                        .. tpTries .. "/" .. ENCHANT_MAX_TELEPORT_TRIES .. ")")
                    task.wait(3)
                end
            end
            if Cancelled() then
                StopAndReturn(nil)
                return
            end
            if not arrived then
                StopAndReturn("到不了龙爪贤者（" .. ENCHANT_MAX_TELEPORT_TRIES .. " 次）；保留本轮，30秒后重试")
                return
            end
            local flags
            pcall(function() flags = require(RS.Modules.Flags) end)
            local net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
            local enchantRemote = net and net:FindFirstChild("RF/EnchantInvoke")
            if not enchantRemote and net then
                pcall(function() enchantRemote = net:WaitForChild("RF/EnchantInvoke", 10) end)
            end
            local remotes = RS:FindFirstChild("Remotes")
            local commF = remotes and remotes:FindFirstChild("CommF_")
            if not enchantRemote and not commF then
                StopAndReturn("附魔 remote 不可用；保留本轮，30秒后重试")
                return
            end
            local weaponWaits, checkFails, rollFails = 0, 0, 0
            while not Cancelled() do
                EnchantBeatAt = os.clock()
                local scrollCount = tonumber((ReadEnchantInventory()))
                if Cancelled() then return end
                if scrollCount == nil then
                    StopAndReturn("读取卷轴库存失败；保留本轮，30秒后重试")
                    return
                end
                if scrollCount <= 0 then
                    task.wait(0.5)
                    local confirmed = tonumber((ReadEnchantInventory()))
                    if Cancelled() then return end
                    if confirmed == nil then
                        StopAndReturn("无法确认卷轴是否耗尽；保留本轮，30秒后重试")
                        return
                    elseif confirmed <= 0 then
                        StopAutoEnchantOnNoScroll()
                        EnchantRunning = false
                        return
                    end
                    scrollCount = confirmed
                end
                local tool = FindEnchantWeapon()
                if not tool then
                    weaponWaits = weaponWaits + 1
                    if weaponWaits > ENCHANT_MAX_WEAPON_WAITS then
                        StopAndReturn("未找到所选武器（" .. tostring(_G.EnchantWeaponName)
                            .. "）；保留本轮，30秒后重试")
                        return
                    end
                    SetEnchantStatus("未找到所选武器，等待武器可用 ("
                        .. weaponWaits .. "/" .. ENCHANT_MAX_WEAPON_WAITS .. ")")
                    task.wait(5)
                else
                    local checked, before = pcall(function()
                        return InvokeEnchantAction(flags, enchantRemote, commF, "Check", tool)
                    end)
                    if Cancelled() then return end
                    if not checked or type(before) ~= "table" then
                        checkFails = checkFails + 1
                        if checkFails > ENCHANT_MAX_CHECK_FAILS then
                            StopAndReturn("读取武器附魔数据失败（" .. ENCHANT_MAX_CHECK_FAILS
                                .. " 次）；保留本轮，30秒后重试")
                            return
                        end
                        SetEnchantStatus("读取武器附魔失败，重试中 ("
                            .. checkFails .. "/" .. ENCHANT_MAX_CHECK_FAILS .. ")")
                        task.wait(3)
                    else
                        checkFails = 0
                        pcall(EnchantView.Show, tool.Name, before.Modifiers)
                        local _, beforeHit = DescribeEnchantResult(before.Modifiers)
                        if beforeHit then
                            StopAutoEnchantOnHit()
                            EnchantRunning = false
                            return
                        end
                        local upgradeIssue = EnchantEligibilityIssue(before)
                        if upgradeIssue then
                            SkipUnavailableEnchant(upgradeIssue)
                            EnchantRunning = false
                            return
                        end
                        local canRoll, whyNot = EnchantCanUseScroll(before, ENCHANT_SCROLL)
                        if Cancelled() then return end
                        if not canRoll then
                            StopAndReturn(tostring(whyNot) .. "；保留本轮，30秒后重试")
                            return
                        end
                        SetEnchantStatus("正在使用神话卷轴附魔 " .. tool.Name)
                        local beforeScrolls = scrollCount
                        SetBusy(true)
                        local rolled, rollResult = pcall(function()
                            return InvokeEnchantAction(flags, enchantRemote, commF, "Enchant", tool, ENCHANT_SCROLL)
                        end)
                        if Cancelled() then return end
                        SetBusy(false)
                        local consumed = false
                        for _ = 1, 8 do
                            task.wait(0.5)
                            if Cancelled() then return end
                            local currentScrolls = tonumber((ReadEnchantInventory()))
                            if Cancelled() then return end
                            if currentScrolls and currentScrolls < beforeScrolls then
                                consumed = true
                                break
                            end
                        end
                        local resultMods = type(rollResult) == "table" and rollResult.Modifiers or nil
                        if type(resultMods) ~= "table" or next(resultMods) == nil then
                            local checkOK, afterInfo = pcall(function()
                                return InvokeEnchantAction(flags, enchantRemote, commF, "Check", tool)
                            end)
                            if Cancelled() then return end
                            if checkOK and type(afterInfo) == "table" then
                                resultMods = afterInfo.Modifiers
                            end
                        end
                        if type(resultMods) == "table" then pcall(EnchantView.Show, tool.Name, resultMods) end
                        local resultText, hit = DescribeEnchantResult(resultMods)
                        if not rolled then
                            resultText = "附魔请求返回错误: " .. tostring(rollResult) .. "; " .. resultText
                        end
                        if consumed then
                            EnchantView.Rolls += 1
                            pcall(EnchantView.Refresh)
                            rollFails = 0
                            EnchantBeatAt = os.clock()
                            SendEnchantWebhook(tool.Name, ENCHANT_SCROLL, resultText, hit, resultMods)
                            if hit then
                                StopAutoEnchantOnHit()
                                EnchantRunning = false
                                return
                            end
                        else
                            rollFails = rollFails + 1
                            if rollFails > ENCHANT_MAX_ROLL_FAILS then
                                StopAndReturn("附魔连续失败（卷轴未消耗）；保留本轮，30秒后重试")
                                return
                            end
                            if not rolled then
                                SetEnchantStatus("附魔请求失败且卷轴未消耗，稍后重试 ("
                                    .. rollFails .. "/" .. ENCHANT_MAX_ROLL_FAILS .. ")")
                            else
                                SetEnchantStatus("服务器尚未确认消耗卷轴，稍后重试 ("
                                    .. rollFails .. "/" .. ENCHANT_MAX_ROLL_FAILS .. ")")
                            end
                            task.wait(3)
                        end
                        task.wait(0.5)
                    end
                end
            end
            StopAndReturn(nil)
        end
        local function StartEnchantRun()
            EnchantRunning = true
            EnchantRunToken += 1
            EnchantLockAt = os.clock()
            EnchantBeatAt = EnchantLockAt
            local token = EnchantRunToken
            task.spawn(function()
                local ok, err = xpcall(function()
                    RunEnchantAfterHeart(token)
                end, function(message)
                    return tostring(message)
                end)
                if token ~= EnchantRunToken then return end
                if not ok then
                    if _G.AutoEnchantOnHeart then
                        PauseAutoEnchant("附魔流程出错: " .. tostring(err) .. "；保留本轮，30秒后重试")
                    else
                        StopAutoEnchant(nil)
                    end
                end
                if not EnchantPending and NavigationOwner == "enchant" then NavigationOwner = nil end
                pcall(ClearHover)
                EnchantRunning = false
            end)
        end
        task.spawn(function()
            while true do
                task.wait(2)
                if not _G.AutoEnchantOnHeart then
                    if EnchantRunning or EnchantPending then
                        EnchantRunToken += 1
                        StopAutoEnchant(nil)
                        EnchantRunning = false
                    end
                    EnchantArmedHeart = nil
                    EnchantHandoff.Release()
                elseif EnchantView.EligibilityBlocked and not EnchantRunning then
                    if not EnchantView.Reading and not EnchantView.NeedsRefresh
                        and os.clock() >= (EnchantView.EligibilityRetryAt or 0) then
                        EnchantView.EligibilityRetryAt = os.clock() + 15
                        EnchantView.ReadCurrent(true)
                    end
                elseif not EnchantView.Checked or EnchantView.Reading or EnchantView.NeedsRefresh or EnchantView.Hit then
                elseif not EnchantRunning then
                    pcall(function()
                        local scrollCount, heartCount = ReadEnchantInventory()
                        if scrollCount == nil or heartCount == nil then return end
                        if not EnchantPending then
                            if EnchantArmedHeart == nil then
                                if scrollCount >= 10 then
                                    EnchantArmedHeart = heartCount
                                    SetEnchantStatus("已持有10个神话卷轴，等待下一颗心脏")
                                else
                                    SetEnchantStatus("等待神话卷轴达到10个")
                                end
                                return
                            elseif heartCount > EnchantArmedHeart then
                                EnchantArmedHeart = heartCount
                                EnchantPending = true
                                EnchantRetryAt = 0
                                EnchantView.Rolls = 0
                            else
                                return
                            end
                        end
                        if os.clock() < EnchantRetryAt then return end
                        if next(WantedEnchantLookup()) == nil then
                            SetEnchantStatus("请先选择至少一个目标附魔；本轮待完成")
                            EnchantRetryAt = os.clock() + 5
                        elseif NavigationOwner ~= nil and NavigationOwner ~= "home-return" and NavigationOwner ~= "enchant" then
                            SetEnchantStatus("导航正被占用（" .. tostring(NavigationOwner) .. "）；本轮待完成")
                            EnchantRetryAt = os.clock() + 5
                        elseif not FindEnchantWeapon() then
                            SetEnchantStatus("未找到所选武器（" .. tostring(_G.EnchantWeaponName) .. "）；本轮待完成")
                            EnchantRetryAt = os.clock() + 5
                        else
                            StartEnchantRun()
                        end
                    end)
                end
            end
        end)
        task.spawn(function()
            while true do
                task.wait(5)
                if NavigationOwner == "enchant" then
                    local lastBeat = EnchantBeatAt
                    if lastBeat <= 0 then lastBeat = EnchantLockAt end
                    if lastBeat > 0 and os.clock() - lastBeat > ENCHANT_LOCK_TIMEOUT then
                        EnchantRunToken += 1
                        PauseAutoEnchant("附魔流程超时（" .. ENCHANT_LOCK_TIMEOUT
                            .. " 秒无进展）；保留本轮，30秒后重试")
                        EnchantRunning = false
                    end
                else
                    EnchantBeatAt = 0
                    EnchantLockAt = 0
                end
            end
        end)
        if _G.AutoEnchantOnHeart then EnchantView.ReadCurrent(false) end
    end
    task.spawn(function()
        local PrevBribeReady = nil
        local PrevLeviathan = false
        local PrevHeartSpawn = false
        local PrevHeartGot = false
        local PrevLowPlayers = false
        local PrevHeartCount = nil
        local PrevScrolls = nil
        while true do
            task.wait(1)
            if _G.WebhookURL and _G.WebhookURL ~= "" then
                pcall(function()
                    if _G.WebhookSendBribeReady then
                        local S = GetBribeStatus()
                        local Ready = S ~= nil and S ~= -1 and S ~= 5
                        if Ready and PrevBribeReady == false then
                            SendWebhookUI(TranslateStatus("[Auto Leviathan] Soborno disponible - progreso " .. tostring(S) .. "/5"), T("wh.title.bribe"))
                        end
                        PrevBribeReady = Ready
                    end
                    if _G.WebhookSendLeviathan then
                        local NowLV = SeaAPI.Leviathan_SegmentsExist()
                        if NowLV and not PrevLeviathan then
                            SendWebhookUI(T("wh.msg.leviathan"), T("wh.title.leviathan"))
                        end
                        PrevLeviathan = NowLV
                    end
                    if _G.WebhookSendHeartSpawn then
                        local Map = workspace:FindFirstChild("Map")
                        local Heart = Map and Map:FindFirstChild("FrozenHeart")
                        local NowSpawn = Heart ~= nil
                        if NowSpawn and not PrevHeartSpawn then
                            SendWebhookUI(T("wh.msg.heartspawn"), T("wh.title.heartspawn"))
                        end
                        PrevHeartSpawn = NowSpawn
                    end
                    if _G.WebhookSendHeartGot then
                        local Map = workspace:FindFirstChild("Map")
                        local Heart = Map and Map:FindFirstChild("FrozenHeart")
                        local HP = Heart and GetHeartPos(Heart)
                        local Got = HP ~= nil and IsFrozenHeartHarpooned()
                        if Got and not PrevHeartGot then
                            SendWebhookUI(T("wh.msg.heartgot"), T("wh.title.heartgot"))
                        end
                        PrevHeartGot = Got
                    end
                    if _G.WebhookSendLowPlayers then
                        local N = #Players:GetPlayers()
                        local Low = N < 5
                        if Low and not PrevLowPlayers then
                            SendWebhookUI(T("wh.lowplayers.msg") .. tostring(N) .. "\n" .. BuildProgressMsg(), T("wh.title.lowplayers"), true)
                        end
                        PrevLowPlayers = Low
                    end
                    if _G.WebhookSendHeartGain then
                        local NowHeart = GetHeartCount()
                        if NowHeart ~= nil then
                            if PrevHeartCount ~= nil and NowHeart > PrevHeartCount then
                                print("[Webhook] Heart obtained, sending...")
                                SendWebhookUI(
                                    T("wh.msg.heartgain")
                                        .. "\nLeviathan Heart: " .. tostring(NowHeart)
                                        .. " (+" .. tostring(NowHeart - PrevHeartCount) .. ")",
                                    T("wh.title.heartgain"))
                            end
                            PrevHeartCount = NowHeart
                        end
                    end
                    if _G.WebhookSendScrollGain then
                        local NowScrolls = GetScrollCounts()
                        if NowScrolls ~= nil then
                            if PrevScrolls ~= nil then
                                local Gained = {}
                                for k, v in pairs(NowScrolls) do
                                    local Old = PrevScrolls[k] or 0
                                    if v > Old then
                                        Gained[#Gained + 1] = tostring(k) .. ": " .. tostring(v)
                                            .. " (+" .. tostring(v - Old) .. ")"
                                    end
                                end
                                if #Gained > 0 then
                                    table.sort(Gained)
                                    print("[Webhook] Scroll obtained, sending...")
                                    SendWebhookUI(
                                        T("wh.msg.scrollgain") .. "\n" .. table.concat(Gained, "\n"),
                                        T("wh.title.scrollgain"))
                                end
                            end
                            PrevScrolls = NowScrolls
                        end
                    end
                end)
            end
        end
    end)
end
do
    local LanguageSection = Tabs.Config:AddSection(T("language"))
    SectionKeys[#SectionKeys + 1] = { element = LanguageSection, key = "language" }
    local LanguageDropdown
    local function SetLanguage(normalized)
        if not normalized or normalized == _G.Language then
            return false
        end
        _G.Language = normalized
        if getgenv then
            getgenv().language = normalized
        end
        pcall(function()
            if LanguageDropdown then
                LanguageDropdown:SetValue(normalized)
            end
        end)
        SaveConfig()
        ApplyLanguage()
        SendNotify(T("notify.title"), T("notify.lang.changed") .. ": " .. normalized)
        return true
    end
    if getgenv and not getgenv().language then
        getgenv().language = _G.Language
    end
    LanguageDropdown = LanguageSection:AddDropdown("language", {
        Title = T("language"),
        Description = T("language.desc"),
        Values = LANGUAGE_LABELS,
        Default = _G.Language,
        Multi = false,
        Callback = function(Value)
            SetLanguage(NormalizeLanguage(Value))
        end,
    })
    task.spawn(function()
        while task.wait(0.5) do
            if getgenv then
                local wanted = NormalizeLanguage(getgenv().language)
                if wanted and wanted ~= _G.Language then
                    SetLanguage(wanted)
                end
            end
        end
    end)
    pcall(function()
        SaveManager:SetLibrary(Fluent)
        InterfaceManager:SetLibrary(Fluent)
        SaveManager:IgnoreThemeSettings()
        SaveManager:SetIgnoreIndexes({})
        InterfaceManager.Settings.MenuKeybind = "G"
        InterfaceManager:SetFolder("AutoLeviathanES")
        SaveManager:SetFolder("AutoLeviathanES/configs")
        InterfaceManager:BuildInterfaceSection(Tabs.Config)
        SaveManager:BuildConfigSection(Tabs.Config)
        SaveManager:LoadAutoloadConfig()
    end)
    Tabs.Config:AddToggle("ui.floatingball", {
        Title = T("ui.floatingball"),
        Description = T("ui.floatingball.desc"),
        Default = _G.RJR_FloatingBall ~= false,
        Callback = function(Value)
            _G.RJR_FloatingBall = Value
            if _G.RJR_SetFloatingBall then
                pcall(_G.RJR_SetFloatingBall, Value)
            end
        end,
    })
end
do
    Tabs.Announce:AddParagraph({
        Title = T("ann.dc"),
        Content = "https://discord.gg/rjrhub",
    })
    local CopyButton = Tabs.Announce:AddButton({
        Title = T("ann.copy"),
        Callback = function()
            pcall(setclipboard, "https://discord.gg/rjrhub")
            SendNotify(T("notify.title"), T("ann.copied"))
        end,
    })
    ButtonKeys[#ButtonKeys + 1] = { element = CopyButton, key = "ann.copy" }
end
ApplyLanguage = function()
    for _, item in ipairs(TabKeys) do
        pcall(SetTabTitle, item.tab, item.key)
    end
    for _, item in ipairs(SectionKeys) do
        pcall(SetSectionTitle, item.element, item.key)
    end
    for idx, element in pairs(Fluent.Options) do
        if T(idx) ~= idx then
            pcall(function()
                element:SetTitle(T(idx))
            end)
            local descKey = idx .. ".desc"
            if T(descKey) ~= descKey then
                pcall(function()
                    element:SetDesc(T(descKey))
                end)
            end
        end
    end
    for _, item in ipairs(ParagraphKeys) do
        pcall(function()
            item.element:SetTitle(T(item.title))
        end)
    end
    for _, item in ipairs(ButtonKeys) do
        pcall(function()
            item.element:SetTitle(T(item.key))
        end)
    end
    if ModeDropdown then
        pcall(function()
            SuppressModeNotify = true
            ModeDropdown:SetValues({ T("mode.captain"), T("mode.follower") })
            ModeDropdown:SetValue(_G.Mode == "Capitán" and T("mode.captain") or T("mode.follower"))
            SuppressModeNotify = false
        end)
    end
    if ReturnModeDropdown then
        pcall(function()
            ReturnModeDropdown:SetValues({ T("return.home"), T("return.boat") })
            ReturnModeDropdown:SetValue((_G.ReturnMode == "Home") and T("return.home") or T("return.boat"))
        end)
    end
    if DestinationDropdown then
        pcall(function()
            DestinationDropdown:SetValues({ T("destination.tiki"), T("destination.hydra") })
            DestinationDropdown:SetValue((_G.LeviathanDestination == "Hydra") and T("destination.hydra") or T("destination.tiki"))
        end)
    end
    if SoloSeaBoatDropdown then
        pcall(function()
            SoloSeaBoatDropdown:SetValues(SoloSeaBoatOptions)
            SoloSeaBoatDropdown:SetValue(_G.SoloSeaBoat)
        end)
    end
    pcall(function()
        if _G.RJR_RefreshStatus then
            _G.RJR_RefreshStatus()
        end
    end)
    pcall(function()
        local V = _G.RJR_EnchantViewer
        if V and V.Tr and _G.RJR_EnchantStatusPara and V.Status and V.Status ~= "" then
            _G.RJR_EnchantStatusPara:SetDesc(V.Tr(V.Status))
        end
        if V and V.Refresh then
            V.Refresh()
        end
    end)
end
do
    task.spawn(function()
        local UserInputService = game:GetService("UserInputService")
        do
            local containers = {}
            if gethui then
                local ok, hui = pcall(gethui)
                if ok and hui then
                    containers[#containers + 1] = hui
                end
            end
            pcall(function()
                containers[#containers + 1] = game:GetService("CoreGui")
            end)
            local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
            if playerGui then
                containers[#containers + 1] = playerGui
            end
            for _, container in ipairs(containers) do
                local old = container:FindFirstChild("RJR_Hub_FloatingBall")
                if old then
                    pcall(function()
                        old:Destroy()
                    end)
                end
            end
        end
        local BallGui = Instance.new("ScreenGui")
        BallGui.Name = "RJR_Hub_FloatingBall"
        BallGui.ResetOnSpawn = false
        BallGui.IgnoreGuiInset = true
        BallGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        BallGui.DisplayOrder = 999
        local ballEnabled = _G.RJR_FloatingBall
        if ballEnabled == nil then
            local option = Fluent.Options and Fluent.Options["ui.floatingball"]
            ballEnabled = option and option.Value
        end
        BallGui.Enabled = ballEnabled ~= false
        local Ball = Instance.new("TextButton")
        Ball.Name = "Orb"
        Ball.Size = UDim2.fromOffset(52, 52)
        if _G.RJR_BallPos then
            Ball.Position = UDim2.fromOffset(_G.RJR_BallPos.X, _G.RJR_BallPos.Y)
        else
            Ball.Position = UDim2.new(0, 16, 0.5, -26)
        end
        Ball.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        Ball.BackgroundTransparency = 0.05
        Ball.AutoButtonColor = false
        Ball.Text = "RJR"
        Ball.Font = Enum.Font.GothamBold
        Ball.TextSize = 15
        Ball.TextColor3 = Color3.fromRGB(240, 240, 245)
        Ball.Parent = BallGui
        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(1, 0)
        Corner.Parent = Ball
        local Stroke = Instance.new("UIStroke")
        Stroke.Thickness = 1.5
        Stroke.Color = Color3.fromRGB(96, 205, 255)
        Stroke.Transparency = 0.2
        Stroke.Parent = Ball
        local parentOk = pcall(function()
            BallGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
        end)
        if not parentOk or not BallGui.Parent then
            BallGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end
        local function IsMenuOpen()
            local root = Window and Window.Root
            return root ~= nil and root.Visible == true
        end
        local function SyncBall()
            if IsMenuOpen() then
                Stroke.Color = Color3.fromRGB(96, 205, 255)
                Stroke.Transparency = 0.15
                Ball.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
                Ball.TextColor3 = Color3.fromRGB(240, 240, 245)
            else
                Stroke.Color = Color3.fromRGB(84, 86, 96)
                Stroke.Transparency = 0.55
                Ball.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
                Ball.TextColor3 = Color3.fromRGB(150, 152, 162)
            end
        end
        local function SetMenuOpen(open)
            local root = Window and Window.Root
            if not root then
                return
            end
            root.Visible = open
            Window.Minimized = not open
            SyncBall()
        end
        _G.RJR_SetFloatingBall = function(enabled)
            BallGui.Enabled = enabled == true
        end
        local dragging, moved, dragLast, movedDist = false, false, nil, 0
        Ball.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                moved = false
                dragLast = nil
                movedDist = 0
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if not dragging then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local now = Vector2.new(input.Position.X, input.Position.Y)
                local step = Vector2.zero
                if dragLast then
                    step = now - dragLast
                end
                dragLast = now
                movedDist = movedDist + step.Magnitude
                if movedDist > 5 then
                    moved = true
                end
                if step.Magnitude > 0 then
                    local screen = BallGui.AbsoluteSize
                    if screen.X <= 0 or screen.Y <= 0 then
                        screen = workspace.CurrentCamera.ViewportSize
                    end
                    local size = Ball.AbsoluteSize
                    local pos = Ball.Position
                    local x = pos.X.Scale * screen.X + pos.X.Offset + step.X
                    local y = pos.Y.Scale * screen.Y + pos.Y.Offset + step.Y
                    Ball.Position = UDim2.fromOffset(
                        math.clamp(x, 0, math.max(0, screen.X - size.X)),
                        math.clamp(y, 0, math.max(0, screen.Y - size.Y))
                    )
                end
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if not dragging then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
                if moved then
                    local pos = Ball.Position
                    _G.RJR_BallPos = { X = pos.X.Offset, Y = pos.Y.Offset }
                else
                    SetMenuOpen(not IsMenuOpen())
                end
            end
        end)
        task.spawn(function()
            while BallGui.Parent do
                SyncBall()
                task.wait(0.25)
            end
        end)
        SyncBall()
    end)
end
UpdateModeLocks()
RefreshPlayerList()
Window:SelectTab(1)
ApplyLanguage()
task.defer(function()
    if _G.SoloSeaFarm and _G.RJR_AutoFullToggle and _G.RJR_AutoFullToggle.Lock then
        pcall(function()
            _G.RJR_AutoFullToggle:Lock()
        end)
    end
    if _G.DragonGunFarm then pcall(SeaAPI.StartDragonAttack) end
    if _G.RemoveFog then pcall(DoRemoveFog) end
    if _G.AutoFastMode then pcall(PerformanceAPI.ApplyAutoFastMode) end
    if _G.FPSBoost then pcall(PerformanceAPI.ApplyFPSBoost) end
end)

SendNotify(T("notify.title"), T("notify.ready"))
end)()
