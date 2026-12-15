import { signOut } from "@/lib/auth/actions";

export default function PrivateLayout({ children }: LayoutProps<"/espace">) {
  return (
    <div className="flex flex-1 flex-col">
      <header className="flex items-center justify-between border-b border-zinc-200 px-4 py-3 dark:border-zinc-800">
        <span className="font-semibold">START IMMO CB</span>
        <form action={signOut}>
          <button type="submit" className="text-sm underline underline-offset-4">
            Se déconnecter
          </button>
        </form>
      </header>
      <main className="flex-1 px-4 py-8">{children}</main>
    </div>
  );
}
