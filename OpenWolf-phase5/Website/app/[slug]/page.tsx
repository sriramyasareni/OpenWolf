import { notFound } from "next/navigation";
import { pages, REPO } from "../content";

export const dynamicParams = false;
export function generateStaticParams() {
  return [...Object.keys(pages), "downloads"].map((slug) => ({ slug }));
}

export default async function Page({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  if (slug === "downloads")
    return (
      <>
        <h1 className="mb-6 text-3xl font-bold">Downloads</h1>
        {REPO ? <a className="text-amber-600 underline" href={`${REPO}/releases/latest`}>Latest release on GitHub</a>
              : <p>There is no public release yet.</p>}
      </>
    );
  const page = pages[slug];
  if (!page) notFound();
  return (
    <>
      <h1 className="mb-6 text-3xl font-bold">{page.title}</h1>
      <ul className="space-y-3">{page.items.map((item) => <li key={item}>{item}</li>)}</ul>
      {REPO && <a className="mt-8 block underline" href={REPO}>GitHub repository</a>}
    </>
  );
}
