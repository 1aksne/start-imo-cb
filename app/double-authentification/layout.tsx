import { signOut } from "@/lib/auth/actions";

export default function MfaLayout({ children }: LayoutProps<"/double-authentification">) {
  return (
    <main className="flex flex-1 items-center justify-center px-4 py-12">
      <div className="flex w-full max-w-sm flex-col gap-6">
        {children}
        <form action={signOut}>
          <button type="submit" className="text-sm underline underline-offset-4">
            Se déconnecter
          </button>
        </form>
      </div>
    </main>
  );
}
