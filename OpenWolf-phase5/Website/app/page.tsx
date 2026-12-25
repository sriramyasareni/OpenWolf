import Link from "next/link";
export default function Home() {
  return (
    <>
      <h1 className="text-4xl font-bold tracking-tight">Your Mac. Your Workspace. Your Freedom.</h1>
      <p className="my-6 text-lg">Small, free macOS utilities that keep your data on your Mac.</p>
      <Link href="/downloads" className="rounded-full bg-amber-500 px-5 py-3 font-semibold text-slate-950">Get OpenWolf</Link>
    </>
  );
}
