import "./globals.css";
import Link from "next/link";
import { pages } from "./content";

export const metadata = { title: "OpenWolf", description: "Free, private utilities for macOS." };

export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className="mx-auto max-w-3xl px-5 py-8 bg-stone-50 text-slate-900 dark:bg-slate-950 dark:text-slate-100">
        <nav className="flex flex-wrap gap-x-4 gap-y-2 text-sm">
          <Link href="/" className="font-bold text-amber-600">OpenWolf</Link>
          {Object.entries(pages).map(([slug, p]) => <Link key={slug} href={`/${slug}`}>{p.title}</Link>)}
          <Link href="/downloads">Downloads</Link>
        </nav>
        <main className="py-12">{children}</main>
      </body>
    </html>
  );
}
