import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "ClearNest — Home Services",
  description: "ClearNest home services. Online bookings are not yet available.",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="antialiased min-h-screen bg-slate-50 text-slate-900">
        {children}
      </body>
    </html>
  );
}
