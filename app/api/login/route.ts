import { NextResponse } from "next/server"

// Läuft auf dem Server: im Docker-Netz direkt zum Backend, sonst über die öffentliche Adresse
const apiUrl = process.env.API_INTERNAL_URL ?? process.env.NEXT_PUBLIC_API_URL

export async function POST(req: Request) {
  try {
    const body = await req.json()

    const res = await fetch(`${apiUrl}/users/login`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    })

    if (!res.ok) {
      return NextResponse.json(
          { message: "Invalid credentials" },
          { status: 401 }
      )
    }

    const authHeader = res.headers.get("authorization")

    const token = authHeader?.replace("Bearer ", "")

    if (!token) {
      return NextResponse.json({ error: "No token" }, { status: 500 })
    }

    const response = NextResponse.json({ success: true })

    response.cookies.set("jwt", token, {
      httpOnly: true,
      sameSite: "lax",
      secure: false,
      path: "/",
      // Gleich lang gültig wie der Token selbst (JWT_EXPIRATION_MILLIS im Backend)
      maxAge: 60 * 60 * 24
    })

    return response
  } catch (err) {
    return NextResponse.json(
        { message: "Server error" },
        { status: 500 }
    )
  }
}