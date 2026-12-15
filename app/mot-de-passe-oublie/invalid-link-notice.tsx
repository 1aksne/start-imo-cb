"use client";

import { useSearchParams } from "next/navigation";

export function InvalidLinkNotice() {
  const searchParams = useSearchParams();
  if (searchParams.get("erreur") !== "lien") return null;

  return (
    <p className="rounded-md border border-red-300 bg-red-50 p-3 text-sm text-red-800 dark:border-red-800 dark:bg-red-950 dark:text-red-300">
      Ce lien n&apos;est plus valable (expiré ou déjà utilisé). Demandez-en un nouveau ci-dessous.
    </p>
  );
}
