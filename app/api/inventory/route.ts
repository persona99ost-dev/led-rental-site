import { NextResponse } from "next/server";
import { createClient } from "@supabase/supabase-js";
import { supabase } from "@/lib/supabase";
import { isAllowedAdminEmail } from "@/lib/admin-auth";

export async function GET() {
  const { data, error } = await supabase
    .from("inventory")
    .select("single_stock, triple_stock")
    .eq("id", 1)
    .single();

  if (error || !data) {
    if (error) console.error("[inventory]", error.message);
    // Fallback to hardcoded defaults if table doesn't exist yet
    return NextResponse.json({ single: 20, triple: 2 });
  }

  return NextResponse.json({ single: data.single_stock, triple: data.triple_stock });
}

export async function PATCH(req: Request) {
  const authHeader = req.headers.get("authorization") ?? "";
  const token = authHeader.replace(/^Bearer\s+/i, "");
  if (!token) {
    return NextResponse.json({ error: "未登入" }, { status: 401 });
  }
  // 用登入者自己的身分寫入，由資料庫規則再擋一次
  const sb = createClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    { global: { headers: { Authorization: `Bearer ${token}` } }, auth: { persistSession: false } }
  );
  const { data: userData, error: userError } = await sb.auth.getUser(token);
  if (userError || !isAllowedAdminEmail(userData?.user?.email)) {
    return NextResponse.json({ error: "無權限" }, { status: 403 });
  }

  const body = await req.json();
  const { single, triple } = body as { single: number; triple: number };

  if (typeof single !== "number" || typeof triple !== "number") {
    return NextResponse.json({ error: "Invalid input" }, { status: 400 });
  }

  const { data: updated, error } = await sb
    .from("inventory")
    .update({ single_stock: single, triple_stock: triple, updated_at: new Date().toISOString() })
    .eq("id", 1)
    .select("id");

  if (error) return NextResponse.json({ error: error.message }, { status: 500 });
  // 權限規則擋下時不會報錯，只會改到 0 筆
  if (!updated?.length) return NextResponse.json({ error: "沒有更新到庫存" }, { status: 403 });
  return NextResponse.json({ success: true, single, triple });
}
