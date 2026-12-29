import { NextResponse } from "next/server";

export async function POST() {
  return NextResponse.json(
    { error: "Bookings are currently unavailable." },
    { status: 503 }
  );
}
