import Link from "next/link";

export default function Home() {
  return (
    <main className="flex flex-1 flex-col items-center justify-center gap-4 px-4 text-center">
      <h1 className="text-3xl font-semibold tracking-tight">START IMMO CB</h1>
      <p className="max-w-md text-zinc-600 dark:text-zinc-400">
        Plateforme de gestion locative — en cours de construction.
      </p>
      <Link
        href="/connexion"
        className="rounded-md bg-zinc-900 px-4 py-2 font-medium text-white dark:bg-zinc-100 dark:text-zinc-900"
      >
        Se connecter
      </Link>
    </main>
  );
}
