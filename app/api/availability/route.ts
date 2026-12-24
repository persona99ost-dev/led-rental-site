import { NextResponse } from "next/server";
import { createServerSupabase } from "@/lib/supabase-server";

export const dynamic = "force-dynamic";

function isDate(v: string | null): v is string {
  return !!v && /^\d{4}-\d{2}-\d{2}$/.test(v) && !Number.isNaN(Date.parse(v));
}

// 前台查檔期專用。只回傳「已訂幾台」和「最早哪天歸還」，
// 不可加任何客戶欄位：這支不用登入就能呼叫。
export async function GET(req: Request) {
  const params = new URL(req.url).searchParams;
  const start = params.get("start");
  const end = params.get("end");
  const productType = params.get("product_type");

  if (!isDate(start) || !isDate(end) || (productType !== "single" && productType !== "triple")) {
    return NextResponse.json({ error: "Invalid input" }, { status: 400 });
  }

  const { data, error } = await createServerSupabase()
    .from("bookings")
    .select("quantity, end_date")
    .eq("status", "confirmed")
    .eq("product_type", productType)
    .lte("start_date", end)
    .gte("end_date", start)
    .order("end_date", { ascending: true });

  if (error) {
    console.error("[availability]", error.message);
    return NextResponse.json({ error: "Unavailable" }, { status: 500 });
  }

  return NextResponse.json({
    booked: data.reduce((sum, b) => sum + b.quantity, 0),
    earliest_end: data[0]?.end_date ?? null,
  });
}
