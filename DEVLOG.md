# LED 租賃網站 — 開發日誌

> **維護規則：** 每次修改功能後，必須在此補上一筆記錄。格式：日期、版本號、變更項目、原因。
> 這份日誌是產品進化的歷史記錄，日後追蹤問題或回顧功能演進時的第一參考點。

---

## v1.12.4 — 2026-12-31：修正後台「補寄確認信」的金額、狀態和預覽視窗

**變更：**
- `app/api/confirm-booking/route.ts`、`app/admin/bookings/AdminBookingsClient.tsx`：補寄的信和寄出前的預覽加上假日加成，算法與 `notify-booking` 相同
- `app/admin/bookings/AdminBookingsClient.tsx`：補寄後不再把狀態改成「已收款」，改為提醒收到款項後按「確認已收款」
- `app/admin/bookings/AdminBookingsClient.tsx`：補寄預覽改到「預訂詳情」上層（`z-[60]`）

**原因：**
- 進場或撤場遇週六日時，補寄的金額比第一封信少
- 客戶還沒付款就變成已收款，機台也會被佔住
- 兩個視窗同層，預覽被「預訂詳情」蓋住，按不到「確認寄出」

**驗證：**
- 2,520 種日期、機型、台數、加購組合：補寄的信和第一封信的金額、付款期限都相同（修正前有 1,224 種不同）
- 本機用假資料庫和假信箱操作後台：預覽看得到、可寄出，寄出後狀態維持「待付款」；沒有寄出真的信
- `npm run build` 通過

---

## v1.12.3 — 2026-12-31：修正契約長句被切掉，寄信從數分鐘縮短

**變更：**
- `public/fonts/NotoSansTC-Regular.ttf`（取代同名 `.woff`）、`lib/contract-pdf.tsx`：字型內容不變，只改成不壓縮的格式
- `lib/contract-pdf.tsx`：加上 `Font.registerHyphenationCallback`，讓中文逐字換行；數字英文不拆，標點不放行首

**原因：**
- 套件鎖定的 fontkit 2.0.4 讀 WOFF 時很慢。正式站寄一次信，舊字型 74 秒，v1.12.2 的完整字型 3 分 46 秒，接近 Vercel 5 分鐘上限，也很耗免費方案的運算時間
- 不要再換回 WOFF
- v1.12.2 補齊標點後，契約長句不再換行，個人契約有 9 行超出頁面、後面的字被切掉（原本是靠缺字的標點處斷行）

**驗證：**
- 本機用鎖定的版本產生契約：舊 WOFF 約 46 秒，TTF 約 0.2 秒；個人、公司、超長名稱地址 3 種契約都沒有超出頁面，條文沒有漏字
- `npm install --no-package-lock` 會裝到較新的版本，測不出這個問題；測契約速度要用鎖定的版本

---

## v1.12.2 — 2026-12-31：修正契約勾選框、6 天以上通知信、客戶回信地址

**變更：**
- `public/fonts/NotoSansTC-Regular.woff`：換成完整的 Noto Sans TC（6,607 字 → 20,745 字，1.4MB → 4.2MB），契約 PDF 的 ■、□ 和全形標點都印得出來
- `app/api/notify-booking/route.ts`：租期超過 `RATES.maxDays` 時，不再請客戶在期限前匯款，改為請客戶等報價確認，並附上 LINE 按鈕聯繫業務
- `app/api/notify-booking/route.ts`、`app/api/confirm-booking/route.ts`：寄給客戶的信加上 `replyTo: help@csknight.com`

**原因：**
- 原字型缺 ■、□、，、（）、：、；，契約看不出勾選了哪一項
- 6 天以上的信先請客戶匯訂金，後面又說費用另外報價，前後矛盾
- 客戶直接回信會寄到寄件用的 Gmail，不會到 help@csknight.com

**驗證：**
- 本機用寄信程式產生 3 種樣張（6 天個人、5 天個人、3 天公司），契約勾選與標點正確；沒有實際寄信
- `npm run build` 通過

---

## v1.12.1 — 2026-12-29：預約頁寫明固定租金含 5 天，並顯示租期天數

**變更：**
- `app/booking/BookingClient.tsx`：進場與撤場日期下方加上租期說明（讀 `RATES.maxDays`），選好日期後顯示「租期共 N 天」
- `app/booking/BookingClient.tsx`：租期超過上限時，送出不再要求勾選費用確認
- `messages/zh-TW.json`、`en.json`：新增對應文字

**原因：**
- 預約頁原本只有超過上限才提到天數，看不出固定租金含幾天
- 超過上限時畫面不顯示費用確認的勾選框，送出卻要求勾選，客戶送不出預約

**驗證：**
- 本機模擬送出：6 天可送出；5 天沒勾費用仍會擋下
- 正式站選 5 天、6 天，文字與金額正確；沒有實際送出，通知信與契約 PDF 待測

**文件：**
- 新增 `HANDOFF.md`：目前狀態、待驗與未收尾事項

---

## v1.12.0 — 2026-12-29：固定租金的租期上限由 4 天改為 5 天

**變更：**
- `lib/pricing.ts`：`RATES.maxDays` 4 → 5（含進場日）；費用試算、預約頁、拼接模擬、通知信都讀這個值
- `messages/zh-TW.json`、`en.json`：常見問題、費用試算、預約頁的天數說明改為 5 天（活動最多 4 天）
- `app/admin/bookings/AdminBookingsClient.tsx`、`app/api/confirm-booking/route.ts`：原本寫死 5 天，改讀 `RATES.maxDays`

**原因：**
- 設備租賃契約第三條寫「租期 5 日以下」為固定租金，網站卻是超過 4 天就要報價；決定以契約為準
- 每台租金沒有改；進場日照樣計入天數

---

## v1.11.3 — 2026-12-24：天數說明統一為「4 天，含進場日」

**變更：**
- `messages/zh-TW.json`、`en.json`：常見問題、拼接模擬、費用試算、預約頁的天數說明統一為「租期 4 天，含進場日」；常見問題補上「活動最多 3 天」
- `app/api/notify-booking/route.ts`：通知信的「超過 5 天」改讀 `RATES.maxDays`（4 天）

**原因：**
- Jeff 確認進場那天要計費；原本常見問題寫「不含進出場日」，跟實際計費不同
- 計費規則沒有改，只改說明文字

---

## v1.11.2 — 2026-12-24：撤場日改為活動最後一天，修正日期被存成早一天

**變更：**
- `app/booking/BookingClient.tsx`：撤場日自動帶入活動最後一天（原本是後一天）；進場日維持活動前一天，要計費
- `app/booking/BookingClient.tsx`：日期改用當地日期送出，不再被換算成前一天
- `messages/zh-TW.json`、`en.json`：預約頁說明改成「撤場＝活動最後一天」

**原因：**
- Jeff 確認規則：活動 1/20～1/22，1/19 佈展送機要算錢，1/22 當天收，共 4 天
- 原本畫面帶 1/19～1/23（5 天），送出後又因時區存成 1/18～1/22（5 天），合約、通知信和費用都多一天

---

## v1.11.1 — 2026-12-24：查檔期與庫存不再依賴伺服器金鑰

**變更：**
- `app/api/availability/route.ts`：改呼叫資料庫函式 `led_rental_availability`，只拿得到已訂台數和最早歸還日
- `app/api/inventory/route.ts`：讀取用公開金鑰；修改用登入者自己的身分，改到 0 筆會回報錯誤
- `supabase-migration-bookings-lock.sql`：新增上述函式；庫存任何人可讀、只有後台名單能改

**原因：**
- v1.11.0 執行 SQL 後，查檔期和庫存都失敗：正式站的 `SUPABASE_SERVICE_ROLE_KEY` 實際上沒有伺服器權限，一上鎖就跟外人一樣被擋。庫存失敗時會顯示預設值（三折機 2 台），但實際庫存是 0

---

## v1.11.0 — 2026-12-24：客戶預約資料不再公開讀取

**變更：**
- 新增 `app/api/availability/route.ts`：前台查檔期專用，只回傳已訂台數和最早歸還日
- `app/booking/BookingClient.tsx`：查檔期改走上面那支，不再直接讀 `bookings`；畫面和提示文字不變
- 新增 `supabase-migration-bookings-lock.sql`：`bookings` 任何人可新增（限待確認），只有後台名單能讀、改、刪；`inventory` 只由伺服器讀寫
- `supabase-schema.sql`、`spec.md`：拿掉「公開讀取」的舊規則
- `lib/admin-auth.ts`：註明資料庫有同一份名單，要一起改

**原因：**
- 原本的規則讓任何人不用登入就能讀到客戶姓名、電話、身分證字號；專案又開放自行註冊，註冊後可改可刪預約
- 順序：先更新網站，再執行 SQL。反過來的話，前台查不到已訂的檔期

---

## v1.10.3 — 2026-12-24：後台可登入名單改用公司 Gmail

**變更：**
- `lib/admin-auth.ts`：`ADMIN_ALLOWED_EMAILS` 加入公司 Gmail，移除 Jeff 個人 Gmail；`jeff@persona.com.tw` 先保留

**原因：**
- 準備交接，後台不能只有 Jeff 個人的帳號進得去。新帳號要先在 Supabase（Persona Led-rental）建立才能登入；確認能登入後再移除 `jeff@persona.com.tw`

---

## v1.10.2 — 2026-11-04：模擬器折疊時顯示折疊後高度

**變更：**
- `app/simulator/SimulatorClient.tsx`：`MACHINE_CONFIG` 新增 `foldedH`、`foldedDisplayW`、`foldedDisplayH`；形態選「折疊」時，規格欄改顯示折疊後高度（粗體）、展開外觀尺寸、每面顯示尺寸
- `messages/zh-TW.json`、`messages/en.json`：新增 `spec_folded_height`、`spec_height_unchanged`、`spec_approx`、`spec_open_size`、`spec_face_size`
- 數值：兩折機折疊後高約 1110 mm（Jeff 實機量測；規格推算為 1120 mm，以實測為準），每面 640 × 960 mm；三折機高度不變 2065.8 mm，每面 640 × 1920 mm

**原因：**
- Jeff 要求：對折時要讓客戶知道對折後的高度。原本折疊時規格欄仍顯示展開尺寸（2080 mm、顯示 640 × 1920），客戶會誤判

---

## v1.10.1 — 2026-10-13：模擬器三折機恢復可選 3 台

**變更：**
- `app/simulator/SimulatorClient.tsx`：台數上限不再與庫存取小，一律可選到拼接上限（兩折 5、三折 3）；台數超過即時庫存時，報價卡顯示紅字「目前可租 N 台，另外 M 台請洽業務確認」
- `messages/zh-TW.json`、`messages/en.json`：新增 `quote_over_stock`
- 預約頁不變，仍依庫存上限（三折 2 台）擋

**原因：**
- v1.9.0 把台數上限跟庫存連動，三折機庫存 2 台導致模擬器只剩 1–2 台可選；Jeff 要求模擬器看效果應可選滿 3 台

---

## v1.10.0 — 2026-09-27：3D 模擬新增婚宴會場、舞台活動場景

**變更：**
- `lib/sim3d/catalog-scenes.ts`：新增 `ENVS.wedding`（酒紅地毯、香檳布幔、白花拱門、Welcome 迎賓畫架、3 張圓桌＋椅套、水晶吊燈）與 `ENVS.stage`（60cm 舞台＋前緣燈條＋階梯、黑色背幕與活動名稱、桁架門架＋彩色光束、線陣列喇叭、兩排觀眾席）
- `components/sim3d/Scene3D.tsx`：場景可用 `userData.lift` 把 LED 墊高（舞台）、`userData.bg` 指定背景色；鏡頭隨之抬高
- `app/simulator/SimulatorClient.tsx`：場景清單改為 飯店大廳／婚宴會場／展場攤位／舞台活動／門市／建築入口
- `messages/zh-TW.json`、`messages/en.json`：新增 `scene_wedding`、`scene_stage`

**原因：**
- 婚宴與舞台是 LED 租賃主要客群場景，Jeff 要求與 v1.9 一併上線

---

## v1.9.1 — 2026-09-27：折疊後兩面皆正向＋「轉到另一面看」按鈕

**變更：**
- `lib/sim3d/ledModel.ts`：折疊 UV 改為通用換面機制；新增 `wholeFrame` 模式（示範影片用），兩折／三折折疊後正反兩面都顯示完整、正向畫面；客戶上傳素材仍照素材指南排法
- `components/sim3d/Scene3D.tsx`：新增 `demo` 參數與 `flipView()`，鏡頭沿水平繞產品半圈到另一面
- `app/simulator/SimulatorClient.tsx`：折疊時 3D 畫面下方顯示「🔄 轉到另一面看」按鈕
- `messages/zh-TW.json`、`messages/en.json`：新增 `flip_view`

**原因：**
- Jeff 確認：兩折機上半往後折，不論從哪一面看畫面都是正的；示範影片不是頭對頭格式，原本折疊後正面會倒過來
- Jeff 要求折疊後能讓人轉到背面看呈現效果，拖曳旋轉不夠直覺

---

## v1.9.0 — 2026-09-27：拼接模擬器升級：3D 場地模擬＋現場照片合成＋即時報價

**變更：**
- 新增依賴 `three`（+ `@types/three`）：3D 模擬；移植 Persona 3D 型錄的 ledfold 機型與場景
- `lib/sim3d/catalog-scenes.ts`：型錄場景（飯店大廳／展場攤位／門市／建築入口）與建模工具，改用 npm three，貼圖補 sRGB
- `lib/sim3d/ledModel.ts`：兩折機（上片往後翻 180° 磁吸）、三折機（左右片向後折）3D 模型；展開可拼接、素材依台數切割 UV；兩折折疊依素材指南「頭對頭」畫布呈現
- `components/sim3d/Scene3D.tsx`：3D 畫面（旋轉／縮放、開合動畫、鏡頭繞到牆後自動隱藏牆面、下載截圖、無 WebGL 時退回平面預覽）
- `components/sim3d/PhotoComposite.tsx` + `lib/sim3d/homography.ts`：上傳現場照片 → 拖四角透視貼上 LED 畫面 → 以照片原解析度下載 PNG
- `lib/sim3d/media.ts`：客戶素材本機讀取（不上傳伺服器）；規定解析度（兩折 344×台數 × 1032、三折 688×台數 × 1032，折疊一律單台畫布），不符時紅字警告並照實機強制拉伸呈現
- `app/simulator/SimulatorClient.tsx`：改為「3D 場地／現場照片合成／平面預覽」三分頁；新增形態（展開／折疊）、場景、素材上傳；台數上限＝拼接上限與即時庫存取小；新增即時報價卡（沿用 `pricing.ts` 租金＋設定協助）
- `app/booking/BookingClient.tsx`：支援 `?type=&qty=&setup=` 由模擬器帶入機型、台數、設定協助
- `messages/zh-TW.json`、`messages/en.json`：新增 simulator 相關字串

**原因：**
- 客戶自己看出要幾台、擺起來多大、效果如何，減少來回溝通，並產出可拿去說服主管的示意圖
- Jeff 要求素材可上傳但必須規定解析度，不符者照實強制拉伸，讓客戶看到後果

---

## v1.8.1 — 2026-08-07：補推庫存管理上線 + 修補未授權寫入漏洞

**變更：**
- 補 commit/push 先前只在本機完成的 v1.1.0 庫存管理功能（`app/admin/inventory/`、`app/api/inventory/`、bookings 頁按鈕、booking 頁改 fetch 即時庫存）
- 新增 `lib/admin-auth.ts`：`ADMIN_ALLOWED_EMAILS` 白名單 + `isAllowedAdminEmail()`
- `app/admin/login/LoginClient.tsx`：登入成功後檢查 email 是否在白名單，不在則強制登出並顯示「此帳號沒有後台權限」
- `app/admin/bookings/AdminBookingsClient.tsx`、`app/admin/inventory/InventoryClient.tsx`：已有 session 但 email 不在白名單也擋下並登出，避免繞過登入頁
- `app/api/inventory/route.ts`：PATCH 改為需帶 Supabase access token，伺服器端驗證 email 白名單，未授權回 401/403

**原因：**
1. 庫存管理功能開發完成後一直沒 commit，正式站從未有這個功能；Jeff 詢問後才發現漏推
2. 推上線前發現：這個 Supabase 專案跟其他系統（標案追蹤等）共用 Auth users，後台登入原本沒有角色限制，任何有效帳號都能登入 LED 後台；`PATCH /api/inventory` 更是完全公開、無需登入即可竄改庫存數字，用 service role key 繞過 RLS。上線前立即補上白名單擋下

---

## v1.8.0 — 2026-05-19：產品介紹 & 拼接模擬 加入費用試算 CTA

**變更：**
- `app/products/page.tsx`：產品卡片底部新增第三個按鈕「費用試算」→ /calculator（outlined 樣式）
- `app/simulator/SimulatorClient.tsx`：模擬預覽下方新增「立即預約」+「費用試算」兩個 CTA 按鈕

**原因：**
- 客戶看完產品後習慣直接截圖問價，不主動點費用試算；加橋接 CTA 引導用戶不需要跳回頂端導航

---

## v1.7.2 — 2026-05-12：強制 Vercel 重新部署

**變更：**
- 空 commit 推上 main，觸發 Vercel 從 v1.7.1 乾淨代碼重新建置

**原因：**
- v1.7.1 revert 已推上 GitHub，但 Vercel 卡在 v1.7.0 舊 build，產品介紹頁仍顯示 kiosk 卡片

---

## v1.7.1 — 2026-05-08：移除多產品線架構，恢復純 LED 站（revert）

**變更：**
- `app/products/kiosk/page.tsx`：刪除
- `app/products/led/page.tsx`：刪除
- `app/products/page.tsx`：恢復為純 LED 廣告機頁（兩折機 + 三折雙面機）
- `messages/zh-TW.json` + `messages/en.json`：移除 kiosk_* / overview_* / led_line / kiosk_line / view_details 鍵值

**原因：**
- LED 站保持獨立只賣 LED 廣告機租賃；觸控廣告機（kiosk）另起新站放

---

## v1.7.0 — 2026-05-08：多產品線架構重組（產品線子頁面）

**變更：**
- `app/products/page.tsx`：改寫為產品線入口頁（LED 廣告機 + 觸控廣告機 兩張大卡片）
- `app/products/led/page.tsx`：新建，LED 廣告機專頁（原 /products 的 LED 內容移入）
- `app/products/kiosk/page.tsx`：新建，觸控廣告機專頁（原 kiosk 區塊移入）
- `messages/zh-TW.json` + `messages/en.json`：新增 overview / led_line / kiosk_line / view_details 系列鍵值

**原因：**
- 原設計將所有產品堆在同一頁，擴充新品項後會雜亂
- 改為「產品線入口頁 → 各自子頁」架構，未來加產品只需新增一頁 + 入口卡

---

## v1.6.0 — 2026-05-08：產品頁新增觸控式直立廣告機規格區

**變更：**
- `app/products/page.tsx`：LED 產品下方新增觸控廣告機專區，55"/65" 雙機型規格對照表 + 用途標籤 + LINE 洽詢 CTA
- `messages/zh-TW.json` + `messages/en.json`：新增 kiosk_* 系列 i18n 鍵值（共 19 組）

**規格來源：** 型錄 55K10SK-PRO / 65K10SK-PRO
- 55"：1984×745×389mm / 4K / 350cd/m² / IR觸控20點 / Android 13 / 33.9kg / ≤120W / 庫存28台
- 65"：1999×821×730mm / 4K / 350cd/m² / IR觸控20點 / Android 13 / 64.7kg / 庫存2台

**原因：**
- 擴充產品線至觸控廣告機；租金TBD故採LINE洽詢流程，不接入試算器

---

## v1.5.2 — 2026-05-08：預約表單加入樓層費政策說明框

**變更：**
- `app/booking/BookingClient.tsx`：配送地址下方加入橘色說明框，載明樓層費公式（NT$2,000/層）、外包裝尺寸、兩折機具體例子
- `messages/zh-TW.json` + `messages/en.json`：新增 `floor_policy_title` / `floor_policy_body` / `floor_policy_dim`

**原因：**
- 費用說明僅在試算器，客戶直接到預約頁會不知道有樓層費，事後產生糾紛；在表單送出前明確揭露

---

## v1.5.1 — 2026-05-08：電梯核取方塊加入外包裝尺寸提示

**變更：**
- `app/calculator/CalculatorClient.tsx`：電梯勾選下方依機型顯示外包裝尺寸（兩折機：84×102.5×130.5cm；三折機：確認中）
- `messages/zh-TW.json` + `messages/en.json`：新增 `elevator_dim_single` / `elevator_dim_triple` 鍵值

**原因：**
- 客戶需要知道外包裝實際尺寸才能判斷電梯能否進入，否則勾選「有電梯」結論不準確

---

## v1.5.0 — 2026-05-08：費用試算器新增樓層搬運費計算

**變更：**
- `lib/pricing.ts`：新增 `RATES.floorSurchargePerFloor: 2000`（NT$1,000/人 × 最少2人）及 `getFloorSurcharge(floor, hasElevator)` 函式
- `app/calculator/CalculatorClient.tsx`：新增「交貨樓層」數字輸入 + 「有電梯」核取方塊；無電梯時即時顯示樓層費公式並計入總價
- `messages/zh-TW.json` + `messages/en.json`：新增 floor 相關 i18n 鍵值

**原因：**
- 配送費用含運至1樓；若無電梯需人工搬樓，按 NT$1,000/人 × 最少2人 × 超過1樓的樓數計算，讓客戶自助試算後有完整費用預期

---

## v1.4.5 — 2026-05-08：加入三折機背面示範影片，切換tab自動選用

**變更：**
- `public/videos/demo-back-a.mp4`：新增三折機專用背面示範影片（344×1032，左右各半設計）
- `app/guide/GuideClient.tsx`：DEMO_VIDEOS 加入 "back-a"；切換到三折 tab 時 useEffect 自動將 selA 設為 index 4（back-a）
- `messages/zh-TW.json` + `messages/en.json`：新增 `demo_E` 標籤「背面示範」

**原因：**
- 原示範影片（機器人/車等）主體在中央，HalfPanel 裁切後內容不自然；專用 344×1032 背面畫布影片左右各設計內容，裁切後面板1/3 各自顯示正確，無壓縮感

---

## v1.4.4 — 2026-05-08：修正三折機面板解析度（面板2=344×1032，面板1/3各172×1032）

**變更：**
- `messages/zh-TW.json` + `messages/en.json`：
  - `panel1/3_label`：標注 172 × 1032
  - `panel2_label`：標注 344 × 1032
  - `triple_footer`：加入各面板尺寸標注
  - `triple_tips_a`：背面A改為 344×1032（A右半172＋A左半172）
  - `triple_tips_b`：正面B改為 344×1032（原誤標 688×1032）
- `app/guide/GuideClient.tsx`：
  - `W` 拆分為 `W1=35`（面板1/3）和 `W2=70`（面板2）
  - 平面展開圖中面板2顯示為面板1/3的2倍寬，符合實際比例

**原因：**
- Jeff 與美工同事確認：三折機全展開 688×1032，其中面板2為344×1032（中央正面），面板1和3各為172×1032（兩側折疊為背面）。之前誤以為三個面板等寬

---

## v1.4.3 — 2026-05-08：修正兩折機素材規格說明 + 三折機背面組成標注

**變更：**
- `messages/zh-TW.json` + `messages/en.json`：
  - 兩折機：`single_desc`、`back_label`、`front_label`、`single_tips_a/b/note` 全面更正
  - 三折機：`triple_tips_a` 加注 A右半＋A左半各 344×1032 組成

**原因：**
- Jeff 確認兩折機規格有誤：機器對折後每面實際解析度為 344×516，並非 344×1032。客戶應設計一個 344×1032 畫布，上下各放一段 344×516 影片且頭對頭排列，而非兩個各自獨立的全高影片
- 三折機背面（A右半＋A左半）需標注各為 344×1032 獨立面板，讓客戶了解拼接結構

---

## v1.4.2 — 2026-05-07：三折機面板1/3影片同步

**變更：**
- `app/guide/GuideClient.tsx`：TripleGuide 加入 useRef + useEffect，面板1 的 timeupdate 事件強制同步面板3 currentTime（誤差 > 50ms 才修正）；HalfPanel 新增 videoRef prop，移除已無用的 mirror prop

**原因：**
- 面板1和面板3是同一部影片的左右半邊，各自獨立播放時會有時間差，視覺上誤以為是不同影片

---

## v1.4.1 — 2026-05-07：三折機素材指南正背面修正

**變更：**
- `app/guide/GuideClient.tsx`：面板 1 移除鏡像（`mirror` prop 刪除）；步驟一選擇器在三折 tab 下 A=背面、B=正面（與單折相反）
- `messages/zh-TW.json` + `messages/en.json`：panel1_label 改「A 右半（正常）」、panel3_label 改「A 左半（正常）」；triple_footer / triple_tips_a/b 正背面文字對調

**原因：**
- 三折機正面（面向主要觀眾）是面板 2（B畫面），背面才是面板 1＋3（A畫面）；原始示意圖正背面標籤貼反且面板 1 誤標為鏡像

---

## v1.4.0 — 2026-05-07：素材製作指南頁面

**變更：**
- 新增 `app/guide/page.tsx` + `app/guide/GuideClient.tsx`：素材製作指南互動頁面
- 兩折機分頁：選取 A/B 兩段素材後，即時呈現平面展開示意圖（背面素材以 rotate 180° 呈現）與折疊後正背面效果預覽
- 三折雙面機分頁：選取 A/B 兩段素材後，呈現三面板平面圖（面板 1 水平鏡像）與折疊後效果預覽
- `components/Navbar.tsx`：導覽列新增「素材指南」連結（在拼接模擬後）
- `messages/zh-TW.json` + `messages/en.json`：加入 nav.guide 翻譯

**原因：**
- 客戶常問「影片要怎麼製作」，尤其背面旋轉 180° 和三折鏡像規則需要視覺化說明

---

## v1.3.4 — 2026-05-07：模擬器功耗顯示 + 預約截止邏輯

**變更：**
- `app/simulator/SimulatorClient.tsx`：MACHINE_CONFIG 加入 `maxPowerW`（兩折機 600W / 三折雙面機 1200W），規格欄依台數動態顯示最大消耗電力；超過 1500W 顯示紅色跳電警示
- `app/booking/BookingClient.tsx`：中午 12 點後封鎖明日預約（最早可選後天）；中午前預約明日時顯示「請於今日 17:00 前完成匯款」提醒

**原因：**
- 曾發生客戶兩台拼接因不知總功耗而跳電
- 中午後接單已來不及安排隔日配送

---

## v1.3.3 — 2026-05-07：修正 iframe 內語言切換失效

**變更：**
- `components/Navbar.tsx`：locale cookie 加入 `SameSite=None; Secure`

**原因：**
- 網站嵌入官網 iframe 時，瀏覽器以 SameSite=Lax 預設封鎖跨域 cookie，導致點英文無效
- 加入 SameSite=None; Secure 後，cookie 可在 iframe 跨域環境中正常寫入與讀取

---

## v1.3.2 — 2026-05-07：促銷輪播暫時隱藏

**變更：**
- `components/PromoBanner.tsx`：`PROMO_ENABLED` 從 `true` 改為 `false`

**原因：**
- 促銷活動內容尚在構思中，暫時隱藏整個輪播欄位，待確定促銷方案後再啟用

---

## v1.3.1 — 2026-05-06：嵌入頁標題修正

**變更：**
- `led-rental-embed.html`：`<title>` 從「LED廣告機租賃 | CS Knight」改為「LED廣告機租賃 | 盛源Persona」

**原因：**
- 嵌入頁顯示在官網底下，連結預覽標題需顯示正確品牌名稱

---

## v1.3.0 — 2026-05-04：PWA 支援

**變更：**
- `next.config.ts`：整合 `next-pwa`，生產環境自動產生 Service Worker
- `app/manifest.ts`：新增 Web App Manifest（名稱、icon、主題色 #0f0f0f）
- `app/layout.tsx`：加入 manifest、Apple Web App meta、apple-touch-icon
- `public/`：新增 icon-192x192.png、icon-512x512.png、icon-180x180.png、apple-touch-icon.png、favicon.ico（深黑底 + 青藍色 LED 像素點陣風格）

**原因：**
- 客戶希望網站可以加入手機主畫面，開啟後像 App 全螢幕體驗

---

## v1.2.0 — 2026-05-04：規格修正 + 租賃天數調整 + 促銷關閉

**變更：**
- `app/products/page.tsx`：兩折機外觀尺寸 664×1920→664×2080×440mm；三折機 640/1280×1920→1280×2065.8×488.8mm（W×H×D）
- `app/products/page.tsx`：規格表新增「最大功耗」欄位（兩折≤600W / 三折≤1200W）
- `lib/pricing.ts`：maxDays 5→4（標準租賃上限改為 4 天）
- `messages/zh-TW.json` + `en.json`：同步更新 FAQ、試算器、預約表單所有「5天」文案→「4天」；更新尺寸說明；新增 power 翻譯鍵
- `components/PromoBanner.tsx`：移除 p0「限時優惠」輪播，目前僅顯示 p1、p2；日後促銷再加回

**原因：**
- Jeff 確認實際機台含底座整機外觀尺寸有深度（D），原本只有 W×H 不完整
- 租賃方案正式改為 1-4 天同價（原 1-5 天）
- 限時優惠 p0 為預留促銷位置，非常態方案，暫時隱藏

---

## v1.1.0 — 2026-04-30：建立官網嵌入檔 led-rental-embed.html

**變更：**
- 新增 `led-rental-embed.html`（位於 led-rental-site 根目錄）
  - 純 HTML iframe，將 `https://led-rental-site.vercel.app` 嵌入，100vw × 100vh
  - 設計為單一靜態檔案，同事上傳到 csknight.com 主機即可讓 `/led-rental.html` 上線
  - Vercel 端若有任何更新，此嵌入檔完全自動同步，同事無需再動

**原因：**
- 客戶需求：在 www.csknight.com/led-rental.html 提供租賃頁面（Dreamweaver 靜態站）
- iframe 方案避免重複維護兩套代碼，所有更新只改 Vercel 端即可

---

## v1.0.9 — 2026-04-30：修正 Email 遺漏假日加成費用

**變更：**
- `app/api/notify-booking/route.ts`：
  - 補上 `getWeekendSurcharge` import
  - 費用計算加入 `weekendFee`（原本 subtotal 未含此項，導致 Email 金額低報）
  - 管理員通知 Email 新增假日加成明細列
  - 客戶確認 Email 新增假日加成明細列

**原因：**
- v1.0.8 加了前端假日加成計算，但 Email 路由未同步更新，造成確認信金額與表單顯示不一致

---

## v1.0.8 — 2026-04-29：週末假日加成（進/撤場日）

**變更：**
- `lib/pricing.ts`：新增 `RATES.weekendSurcharge = 2000`、`getWeekendSurcharge()` 函式
  - 進場日或撤場日為週六/日 → 每台 +2,000（未稅）
  - 同一天進出只算一次
- `app/booking/BookingClient.tsx`：費用摘要自動計算並顯示假日加成
- `messages/zh-TW.json` / `en.json`：新增 `summary_weekend_fee`；calculator `note` 加假日加成說明

**規則：**
- 進場日 = 週末 → +NT$2,000/台
- 撤場日 = 週末（且不同日） → +NT$2,000/台
- 費用試算頁無日期選擇，改在備註說明

## v1.0.7 — 2026-04-29：模擬器規格標籤英文化

**變更：**
- `messages/zh-TW.json` / `en.json`：新增 `spec_physical_size`、`spec_display_size`、`spec_max_units`、`spec_preview_scale`
- `app/simulator/SimulatorClient.tsx`：整機外觀尺寸/顯示尺寸/最多可拼接/預覽比例改用 `t()` 翻譯 key

**原因：**
- 英文版模擬器規格標籤仍顯示中文

---

## v1.0.6 — 2026-04-29：地址欄位 i18n（TaiwanAddressInput）

**變更：**
- `components/TaiwanAddressInput.tsx`：新增 `cityPlaceholder` / `districtPlaceholder` props
- `messages/zh-TW.json` + `messages/en.json`：新增 6 個地址相關翻譯 key
- `app/booking/BookingClient.tsx`：三處 TaiwanAddressInput 全部傳入翻譯 props

**原因：**
- 英文版預約表單縣市/鄉鎮市區/詳細地址欄位仍顯示中文 label 與 placeholder

---

## v1.0.5 — 2026-04-29：修正預約表單英文版缺漏翻譯

**變更：**
- `messages/zh-TW.json` + `messages/en.json`：新增 7 個翻譯 key
  - `id_number_label` / `id_number_hint` / `id_number_placeholder` / `id_number_required`
  - `contract_agree_text`（含 rich text `<link>` 插值）
  - `contract_agree_required` / `price_agree_required`
- `app/booking/BookingClient.tsx`：
  - 身分證欄位改用 `t()` key，英文版顯示「ID / Passport / ARC Number」
  - 契約同意文字改用 `t.rich()` 插入超連結
  - 所有 hardcode 中文錯誤提示改用翻譯 key

**原因：**
- 英文版預約表單身分證欄位與契約同意文字仍顯示中文

---

## v1.0.4 — 2026-04-29：更換 Logo + Navbar 改白底

**變更：**
- `public/logo.jpg`：更換為「盛源 PERSONA」新 Logo（藍紅斜槓 + 中英文字）
- `components/Navbar.tsx`：Navbar 由深色（bg-gray-900）改為白底（bg-white + border-b）
  - 所有連結文字由 text-gray-200 改為 text-gray-700
  - Active/hover 色保留黃色（text-yellow-500）
  - Logo 尺寸微調 h-9→h-10 / width 140→160

**原因：**
- 新 Logo 為深色文字設計，需搭配淺色背景才有對比

---

## v1.0.3 — 2026-04-29：預約表單新增費用確認勾選

**變更：**
- `app/booking/BookingClient.tsx`：費用摘要區塊新增「費用明細確認」checkbox
  - 含稅總金額直接嵌入 label（e.g. NT$ 15,750）
  - 未勾選不能送出，跳出錯誤提示
  - 只在日期已選（有可計算金額）時才出現

**原因：**
- 防止客戶事後爭議說試算金額與實際收費不同；主動勾選即構成明確確認記錄

---

## v1.0.2 — 2026-04-29：預約表單設定協助按鈕顯示價格

**變更：**
- `app/booking/BookingClient.tsx`：半天/整天按鈕新增動態價格顯示
  - 1~5 台（1 人）：半天 NT$3,000 / 整天 NT$4,500
  - 6~10 台（2 人）：半天 NT$6,000 / 整天 NT$9,000
  - 與費用試算頁行為一致

**原因：**
- 客戶需求：預約表單的設定協助選項需標示未稅價格，方便客戶判斷

---

## v1.0.1 — 2026-04-27：北區業務名單更新 + 加權隨機分配

**變更：**
- `Navbar.tsx`：北區 SALES_REPS 更新
  - `0968970633` 改為 `marscsknight`
  - 新增 4 人：0980381600、hsiang860711、0968601499、0908008619
  - 加權陣列：原本 3 人各出現 2 次（各 20%），新增 4 人各出現 1 次（各 10%）

**原因：**
- 北區業務擴編至 7 人，新成員抽中機率調低

---

## v1.0.0 — 2026-04-27：模擬器影片顯示修正 + 新影片上傳

**變更：**
- `public/videos/`：更換 demo-robot.mp4（22MB）、demo-triple-car.mp4（25MB）
- `SimulatorClient.tsx`：影片渲染改為 `object-fit: cover` + `object-position: center bottom`
  - 永遠填滿容器、維持原始比例、從中心裁切、底部 logo 不被吃掉

**原因：**
- 舊影片非全景尺寸，選少台數時黑畫面；新方式無論幾台都不變形

---

## v0.9.9 — 2026-04-27：修正拼接比例說明 + 模擬器新增機型切換

**變更：**
- `DimensionDiagram.tsx`：修正 aspect ratio 標籤
  - 單面/兩折機 × 3台：「比16:9更寬」→「接近 1:1」（實際 1992×1920 ≈ 1.04:1）
  - 三折雙面機 × 2台：「比16:9更寬」→「4:3」（實際 2560×1920 = 精確 4:3）
  - 三折雙面機 × 3台：「超寬幕 2:1」保留（實際 3840×1920 = 精確 2:1，正確）
- `SimulatorClient.tsx`：模擬器新增機型切換 toggle，可直接在頁面內切換單面/兩折機或三折雙面機，無需返回上一頁
- 新增 i18n keys：`config_ratio_near_1_1`、`config_ratio_4_3`、`simulator.type_label`

**原因：**
- 客戶反映比例說明不符實際，且模擬器切換機型需要返回上一頁體驗差

---

## v0.9.6 — 2026-04-27：庫存調整 + 付款截止邏輯改為租賃日前 N 個工作天

**變更：**
- `app/booking/BookingClient.tsx`：單面機庫存上限 24 → 20
- `lib/payment.ts`：`paymentDeadlineDays` 3 → 5；新增 `subtractWorkingDays` 函數
- `app/api/notify-booking/route.ts`：截止日改算「`start_date` 前 5 個工作天」；信件文案同步更新
- `app/api/confirm-booking/route.ts`：同上
- `app/admin/bookings/AdminBookingsClient.tsx`：補寄確認信預覽截止日同步改算法

**原因：**
- 2026-04-27 開會確認：單面機實際庫存 20 台（原 24 台）
- 標準預約付款截止改為「租賃日前 5 個工作天確認匯款」（原為「送單後 3 個工作天」）

---

## v0.9.8 — 2026-04-27：夜間撤場時間標準改為 17:00

**變更：**
- `messages/zh-TW.json`、`messages/en.json`：所有 19:00 → 17:00
- `lib/pricing.ts`：注解更新
- `app/api/notify-booking/route.ts`、`app/api/confirm-booking/route.ts`：信件內時段更新
- `app/admin/bookings/AdminBookingsClient.tsx`：後台預覽更新

**原因：**
- 2026-04-27 開會決議：標準撤場改為 17:00，17:00 後計夜間加成

---

## v0.9.7 — 2026-04-27：前台「標準預約」工作天文案 2→5（i18n）

**變更：**
- `messages/zh-TW.json`：`policy_std_highlight` "2 個工作天" → "5 個工作天"
- `messages/en.json`：`policy_std_highlight` "2 business days" → "5 business days"

**原因：**
- v0.9.6 漏改前台靜態文案（i18n 翻譯檔），補齊與後端邏輯一致

---

## v0.1.0 — 2026-04-21：專案初始化 + 基礎架構

**建立內容：**
- Next.js 14 (App Router) + TypeScript + Tailwind CSS 專案骨架
- next-intl i18n 設定（zh-TW / en 雙語）
- Supabase client 設定（`lib/supabase.ts`、`lib/supabase-server.ts`）
- 首頁 Hero + Feature Cards + 快速導覽
- 產品介紹頁（單面機 vs 三折雙面機規格並排）
- 產品圖片加入（`public/images/single.png`、`triple.png`）
- Navbar + LineButton 浮動按鈕元件

**原因：** 專案從零開始建立，確立技術棧與頁面結構。

---

## v0.2.0 — 2026-04-21：核心功能頁面

**建立內容：**
- `/simulator`：Fabric.js 拼接視覺模擬器（1/2/3 台切換、圖片上傳、比例框渲染、下載預覽圖）
- `/calculator`：費用試算器（產品類型選擇、台數加減、天數輸入、設定協助/運費選項、即時計算）
- `/booking`：預約表單（react-datepicker 日期區間、聯絡資訊欄位、Supabase 寫入）
- `/admin/login`：管理員登入（Supabase Auth）
- `/admin/bookings`：後台管理（月曆視圖 + 清單視圖）
- `lib/pricing.ts`：費率設定（單面 15,000 / 三折 18,000 元/台，含 3-4 天）

**原因：** 建立完整功能頁面，讓客戶可以自助試算、預約，管理員可查看預訂。

---

## v0.3.0 — 2026-04-21：庫存可用性查詢

**變更：**
- 新增 `/api/check-availability` 或前端庫存查詢邏輯
- 預約表單加入庫存查核，避免重複預訂同一時段

**原因：** 防止客戶選到已滿的日期，提升預約準確性。

---

## v0.3.1 — 2026-04-21：文案修正（戶外→室內）

**變更：**
- 首頁功能卡片文案從「戶外高亮度」改為「室內適用」
- 產品規格描述修正

**原因：** 產品實際為室內型 LED，對外文案需正確。

---

## v0.4.0 — 2026-04-22：Email 通知功能

**變更：**
- 新增 `/api/notify-booking/route.ts`：客戶送出預約後，自動發 Email 通知
- 發信方式歷經三次迭代：
  1. Resend.dev（無需域名驗證）→ 改為
  2. Nodemailer via jeff@persona.com.tw SMTP → 改為
  3. Gmail SMTP (smtp.gmail.com:587)（最終方案）
- 收件人：help@csknight.com

**原因：** 管理員需要即時收到新預訂通知，不能只靠後台查詢；SMTP 方案因域名/憑證問題多次調整，最終確定 Gmail SMTP 最穩定。

---

## v0.4.1 — 2026-04-22：i18n 完整翻譯 + 尺寸示意圖

**變更：**
- 補齊所有頁面中英文翻譯鍵值（`messages/zh-TW.json`、`messages/en.json`）
- 新增 `DimensionDiagram` 元件：產品尺寸視覺示意圖

**原因：** 確保雙語功能完整，且產品規格需要視覺化輔助說明。

---

## v0.4.2 — 2026-04-22：試算器輸入體驗優化 + 長租提醒

**變更：**
- 試算器：天數輸入改為自由輸入（原本固定 1-3 台 radio），加入 +/- 按鈕
- 超過 5 天自動顯示「長租提醒」，引導至 LINE@ 聯繫業務報價
- 修正計算邏輯（數字邊界值保護）

**原因：** 客戶可能租超過 5 天（展覽布展），長租報價需要人工確認，不適合系統自動計算。

---

## v0.4.3 — 2026-04-22：i18n 文案微調（布展/撤場日期）

**變更：**
- 日期相關文案從「開始/結束」改為「布展日/撤場日」
- 運費說明文字更新

**原因：** 用業界習慣用語，讓客戶更清楚日期含義。

---

## v0.5.0 — 2026-04-22：後台管理功能強化

**變更：**
- 後台清單新增「估算費用」欄位（從 pricing lib 即時計算）
- 超過 5 天顯示「專案報價」
- 每筆預訂新增刪除按鈕（列表 + 詳情 modal 都有，附確認對話框）
- 一鍵匯出 CSV（含 BOM，Excel 開啟不亂碼）

**原因：** 管理員需要快速估算每筆預訂費用，並能刪除無效訂單；CSV 匯出方便與會計對帳。

---

## v0.5.1 — 2026-04-22：預約日曆日期邏輯修正

**變更：**
- `BookingClient.tsx`：`filterDate` 改為只封鎖今天以前的日期
- 庫存查詢改為呼叫 `checkAvailability` API（查詢實際已訂台數），不在 filterDate 內封鎖
- 試算器天數欄位加入提示文字（「請含布展及撤場天數」）

**原因：** 原本的 filterDate 實作會錯誤封鎖部分可用日期，導致客戶無法選到實際有庫存的日期。

---

## v0.5.2 — 2026-04-23：設定協助費結構化 + MAX_STANDARD_DAYS 統一

**變更：**
- `lib/pricing.ts`：`setup: 0` 改為 `setup: { halfDay: 3000, fullDay: 4500 }`（每人未稅）；`maxDays` 從 4 改為 5；新增 `getSetupPersons(qty)` 和 `getSetupFee(option, qty)`；`calculateTotal` 參數 `addSetup: boolean` 改為 `setupOption: 'none'|'half'|'full'`
- `app/calculator/CalculatorClient.tsx`：設定協助從 checkbox 改為三段按鈕（不需要/半天/整天），即時顯示建議人數和費用；`MAX_STANDARD_DAYS` 改為從 `RATES.maxDays` 讀取
- `app/booking/BookingClient.tsx`：設定協助同步改為三段按鈕；表單欄位 `add_setup` 改為 `setup_option`
- `lib/supabase.ts`：Booking type `add_setup: boolean` 改為 `setup_option: 'none'|'half'|'full'`
- `app/admin/bookings/AdminBookingsClient.tsx`：CSV 匯出、清單、詳情 modal 同步顯示「半天」/「整天」/「否」
- `app/api/notify-booking/route.ts`：Email 通知同步更新設定協助欄位
- `supabase-schema.sql`：`add_setup BOOLEAN` 改為 `setup_option TEXT CHECK ('none'|'half'|'full')`
- `messages/zh-TW.json` + `en.json`：新增 setup_option_label、setup_none/half/full、setup_persons_hint、setup_rate_hint

**原因：**
設定協助費需依台數給出建議人數（1~5台1人，6~10台2人），並讓客戶選半天或整天，而非只有是/否。同時修正兩個檔案 maxDays 不一致的 bug。

⚠️ **資料庫 Migration 需手動執行（Supabase）：**
```sql
ALTER TABLE bookings
  DROP COLUMN add_setup,
  ADD COLUMN setup_option TEXT DEFAULT 'none' CHECK (setup_option IN ('none', 'half', 'full'));
```

---

## v0.6.0 — 2026-04-23：活動日期兩層設計 + 夜間加成 + 發票選項

**變更：**
- `app/booking/BookingClient.tsx`：
  - 新增「活動日期」欄位（起/迄），自動帶入進場日（活動前1天）與撤場日（活動後1天），可手動覆蓋
  - 新增「預計撤場時間」兩段選擇：白天（20:00前）/ 夜間（20:00-22:00，加收服務費）
  - 新增「發票需求」：二聯式（個人）/ 三聯式（公司），選公司時展開公司抬頭、統一編號、發票地址欄位
- `lib/pricing.ts`：新增 `nightSurcharge: 2000`（PLACEHOLDER，Jeff 確認後修改）
- `lib/supabase.ts`：Booking type 新增 event_start_date, event_end_date, teardown_time, invoice_type, invoice_company, invoice_tax_id, invoice_address；quantity 改為 number
- `supabase-schema.sql`：對應新增欄位；quantity CHECK 移除（允許 1-10）
- `messages/zh-TW.json` + `en.json`：新增所有對應 i18n key

**原因：**
1. 進退場時間問題：客戶填活動日期，系統自動推算租賃天數，同時說明「當日送達需備註」，降低客訴
2. 夜間加成：展會結束後 20:00-22:00 撤場需加成服務費，20:00 前為標準服務
3. 發票：部分客戶需三聯式，收集公司資訊同時服務行銷需求

⚠️ **Supabase Migration（需手動執行）：**
```sql
ALTER TABLE bookings
  ADD COLUMN event_start_date DATE,
  ADD COLUMN event_end_date DATE,
  ADD COLUMN teardown_time TEXT DEFAULT 'daytime' CHECK (teardown_time IN ('daytime', 'night')),
  ADD COLUMN invoice_type TEXT DEFAULT 'personal' CHECK (invoice_type IN ('personal', 'company')),
  ADD COLUMN invoice_company TEXT,
  ADD COLUMN invoice_tax_id TEXT,
  ADD COLUMN invoice_address TEXT;

-- 若 quantity 有 CHECK (quantity IN (1,2,3)) 需移除：
ALTER TABLE bookings DROP CONSTRAINT IF EXISTS bookings_quantity_check;
```

---

## v0.7.0 — 2026-04-23：預約表單費用摘要

**變更：**
- `app/booking/BookingClient.tsx`：在送出按鈕前新增「費用摘要」區塊，即時顯示：
  - 租賃費用、設定協助費（若有選）、夜間撤場服務費（若選夜間）
  - 小計（未稅）/ 營業稅（5%）/ 估算總費用（含稅）
  - 天數超過 5 天時改顯示「專案報價」提示
- `lib/pricing.ts`：import `calculateTotal`、`RATES` 供表單即時計算
- `messages/zh-TW.json` + `en.json`：新增 summary_title、summary_rental_fee、summary_setup_fee、summary_night_fee、summary_subtotal、summary_tax、summary_total、summary_note、summary_quote_required

**原因：**
客戶填完表單後，在送出前能即時看到費用分解（含稅），減少事後對帳疑慮；夜間加成和設定協助費的金額也會即時反映在摘要裡。

---

## v0.7.1 — 2026-04-23：夜間加成時間更正 + 費率前置顯示

**變更：**
- `messages/zh-TW.json` + `en.json`：夜間撤場時段從 20:00 改為 19:00（`teardown_hint`、`teardown_daytime`、`teardown_night`）
- 新增費率提示文字：hint 說明「NT$2,000/台，未稅」，按鈕標籤顯示「+NT$2,000/台」，讓客戶選擇前先有定價資訊
- `lib/pricing.ts`：`nightSurcharge` 備註更新為 19:00-22:00

**原因：**
同事確認後，展場撤場時間為 19:00，非 20:00；費率需在選項旁明確顯示，讓客戶決策前知道加成金額。

---

## v0.7.2 — 2026-04-23：Logo 更換 + 模擬器間距改虛線

**變更：**
- `public/logo.png`：換成盛源 PERSONA 新 logo（含 logo 色帶）
- `app/simulator/SimulatorClient.tsx`：`GAP` 改為 0，台與台之間改用白色虛線（`setLineDash([8,5])`）顯示分界；空白狀態的 placeholder 也改為虛線分隔

**原因：**
Logo 更新為正式品牌圖；模擬器原本 4px 黑色間距視覺上容易誤判為物理間隙，改虛線讓客戶清楚知道「這是兩台拼接的邊界，非實際空隙」。

---

## v0.7.3 — 2026-04-23：產品頁嵌入 YouTube 介紹影片

**變更：**
- `app/products/page.tsx`：products 陣列新增 `youtubeId` 欄位；每張產品卡的圖片下方加入 16:9 YouTube embed iframe
  - 單面/兩折機：urffISPwXK4
  - 三折雙面機：l5qzBeU3Cps

**原因：**
客戶在產品頁即可直接看到產品實際運作影片，降低詢問門檻。

---

## v0.8.0 — 2026-04-23：模擬器全面影片化

**變更：**
- `app/simulator/SimulatorClient.tsx`：完全移除 Canvas + 圖片上傳，改為 HTML5 video 展示
  - 單面機：機器人影片（344×1032），支援 1–5 台拼接
  - 三折機：汽車影片（688×1032），支援 1–3 台拼接
  - 同一影片時橫跨所有 panel 統一播放（unified mode）
  - 虛線分隔台與台邊界
  - 底部說明：每台可播不同素材
- `public/videos/`：新增 demo-robot.mp4、demo-car.mp4、demo-jewelry.mp4、demo-triple-car.mp4
- `messages/zh-TW.json` + `en.json`：更新副標題（移除「上傳圖片」），新增 content_rec_label、multi_content_note 等 key

**原因：**
客戶不需要自備圖片，直接看真實影片展示效果更有說服力；統一拼接模式讓客戶看到「完整牆面」的視覺感。

---

## v0.8.1 — 2026-04-23：產品頁 YouTube 影片 + Logo 更換

**變更：**
- `public/logo.png`：換成盛源 PERSONA 正式 logo（960×107px）
- `app/products/page.tsx`：每個產品卡加入 YouTube 16:9 embed
  - 單面/兩折機：urffISPwXK4
  - 三折雙面機：l5qzBeU3Cps

**原因：**
品牌識別更新；產品頁讓客戶直接看到實際運作影片。

---

## v0.9.3 — 2026-04-23：首頁加入租賃下單流程示意圖

**變更：**
- `app/page.tsx`：新增「租賃下單流程」section（id="process"），置於 Feature Cards 和 Quick Nav 之間
- 桌機：5步橫排箭頭 clip-path 設計，顏色由深灰漸進至琥珀色
- 手機：直排卡片 + 連接線設計
- 步驟：填寫預約表單 → 時段保留通知 → 簽署合約 → 進場配送 → 撤場歸還

**原因：**
客戶需要視覺化下單流程說明，參考競品設計（nugensrental.com.tw）做成 code 元件取代靜態圖片。

---

## v0.9.2 — 2026-04-23：LINE 按鈕改用 ti/p 格式 + 客戶信加發票資訊

**變更：**
- `app/api/notify-booking/route.ts`：LINE 按鈕 href 改用 `https://line.me/R/ti/p/@touchpersona`（`oaMessage` 格式無法正確開啟）
- 客戶確認信「預約資訊」表格加入發票需求、公司抬頭、統編、發票地址欄位（原僅有管理員通知信有此資訊）
- 按鈕說明文字改為「請在手機上開啟，複製上方訊息後貼上傳送」

**原因：**
`line.me/R/oaMessage` 格式無法觸發 LINE OA 開啟；客戶信遺漏發票資訊導致收款方看 CC 信時看不到三聯式資料。

---

## v0.9.1 — 2026-04-23：LINE OA 按鈕 URL 修正

**變更：**
- `app/api/notify-booking/route.ts`：修正客戶確認信 LINE 按鈕 URL 重複帶參數的 bug（`lineUrl` 已含 query string，href 不再額外附加 `?text=`）
- 按鈕文字從「通知會計」改為「傳送 LINE 匯款通知」（反映 LINE OA 身份）
- 說明文字同步更新（移除「會計」字樣）

**原因：**
URL 格式錯誤導致點擊後無法開啟 LINE 官方帳號；文字未反映改為 LINE OA 的設計。

---

## 待辦 / 尚未填入

| 項目 | 狀態 |
|------|------|
| 設定協助費（pricing.ts `setup`） | PLACEHOLDER = 0 |
| 單趟運費（pricing.ts `shipping`） | PLACEHOLDER = 0 |
| MAX_STANDARD_DAYS 不一致（CalculatorClient: 5，pricing.ts: 4） | ✅ 已修正（v0.5.2） |

---

## v0.9.4 — 2026-04-24：英文介面 i18n 補全（Flow / FAQ / 購買洽詢）

**變更：**
- `messages/zh-TW.json` + `messages/en.json`：新增 `flow`、`faq` namespace；`nav` namespace 新增 `sales_*` 系列 key
- `app/page.tsx`：租賃下單流程標題、5步驟內容、訂金政策卡片全部改用 `tFlow()` 翻譯
- `app/faq/page.tsx`：8條 FAQ 問答、頁面標題、聯絡 CTA 全部改用 `t("faq.*")` 翻譯
- `components/Navbar.tsx`：購買洽詢按鈕與 SalesModal（標題、說明、北/中/南區、底部說明）全部改用 `t("nav.sales_*")` 翻譯

**原因：**
英文介面下租賃流程、FAQ、購買洽詢三處全為硬編碼中文，EN 切換後無法正常顯示。

---

## v0.9.5 — 2026-04-24：產品頁 YouTube 自動播放 + 模擬器圖片跨面板顯示

**變更：**
- `app/products/page.tsx`：YouTube iframe src 新增 `?autoplay=1&mute=1&loop=1&playlist=${youtubeId}`，頁面載入後靜音自動播放並循環
- `app/simulator/SimulatorClient.tsx`：
  - 新增圖片上傳功能（Choose Image / Change Image 按鈕）
  - 上傳圖片後，以 `object-fit: cover` 橫跨整個多面板區域，每台自然顯示對應切片（左→右比例分割）
  - 下載預覽功能：canvas 合成圖片 + 虛線分隔線後，下載為 PNG
  - 未上傳圖片時維持原本 demo 影片播放

**原因：**
1. 產品影片靜音自動播放讓訪客更快感受產品效果，不需要主動點擊
2. 模擬器圖片只顯示在正中間而非橫跨所有面板，無法準確呈現多台拼接的視覺效果；現在上傳任意圖片，各台顯示對應的影像切片，貼近現實布展效果

---

## v1.0.0 — 2026-04-28：契約書自動填寫 + 隨確認信寄出 PDF

**變更：**
- `lib/contract-pdf.tsx`（新增）：用 `@react-pdf/renderer` 建立設備租賃契約 PDF 元件，依預約資料自動填入機型台數、租期、交付地址、協助設定選項、發票資訊、乙方身分資訊
- `public/fonts/NotoSansTC-Regular.woff`（新增）：Traditional Chinese 字型（1.4MB），供 PDF 正確渲染中文
- `app/booking/BookingClient.tsx`：新增「身分證字號／統一編號」欄位；新增「我已閱讀並同意租賃契約」勾選框（必填），未勾選無法送出
- `app/api/notify-booking/route.ts`：引入 `renderToBuffer` 與 `ContractPDF`，每次預約送出後自動生成填好的契約 PDF，附加到管理員通知信與客戶確認信
- `supabase-schema.sql`：新增 `id_number`、`delivery_address`、`customer_address` 欄位說明，並附 ALTER TABLE 升級指令供現有 DB 執行

**原因：**
客戶填完預約後，系統自動生成填好的租賃契約 PDF，隨確認信寄給雙方。PDF 格式不可修改，避免 DOCX 各說各話的糾紛風險；勾選框提供明確的同意記錄（結合 IP + 時間戳），作為法律效力依據。

---

## v1.0.1 — 2026-04-28：契約乙方改以公司名義登記 + 模擬器規格修正

**變更：**
- `lib/contract-pdf.tsx`：ContractData 新增 company 欄位；有公司名稱時，乙方登記為公司名稱（代表人：填表人），身分證字號欄改顯示統一編號；頂端立契約書人區塊同步更新
- `app/api/notify-booking/route.ts`：傳遞 company 欄位至 ContractData
- `app/booking/BookingClient.tsx`：公司名稱欄位加說明文字「如填寫公司名稱，契約乙方將登記為公司而非個人」
- `app/simulator/SimulatorClient.tsx`：移除重複灰色 px 行；整機外觀尺寸與顯示尺寸分兩行顯示（single: 664mm/640mm，台數增加依比例）；新增「最多可拼接 6 台」說明

**原因：**
1. 公司派員工填表時，乙方應為公司法人而非個人員工，避免員工離職後求償無門
2. 模擬器規格區塊「344×1032 px」與「建議素材解析度」重複顯示；整機外觀尺寸與顯示尺寸需分開標示

## v1.1.0 — 2026-05-15：後台庫存管理功能

**變更：**
- 新增 `app/api/inventory/route.ts`：GET 讀取庫存、PATCH 更新庫存（Supabase inventory 表）
- 新增 `app/admin/inventory/page.tsx` + `InventoryClient.tsx`：後台庫存管理頁面，業助可手動改兩折機/三折機可租台數
- 修改 `app/booking/BookingClient.tsx`：移除 hardcode `INVENTORY` 常數，改為 mount 時 fetch `/api/inventory`，fallback 預設值 {single:20, triple:2}
- `app/admin/bookings/page.tsx`：加入「📦 庫存管理」按鈕連結至 `/admin/inventory`

**原因：**
業助打單後需手動更新網站庫存，避免網站顯示庫存數與實際可租台數不符。

**注意：** 需在 Supabase 執行以下 SQL 建立資料表：
```sql
CREATE TABLE inventory (
  id INTEGER PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  single_stock INTEGER NOT NULL DEFAULT 20,
  triple_stock INTEGER NOT NULL DEFAULT 2,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
INSERT INTO inventory (single_stock, triple_stock) VALUES (20, 2);
```
