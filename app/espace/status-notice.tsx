"use client";

import { useSearchParams } from "next/navigation";

export function StatusNotice() {
  const searchParams = useSearchParams();
  const message =
    searchParams.get("mot-de-passe") === "modifie"
      ? "Votre mot de passe a été modifié. Vos autres sessions ont été fermées."
      : searchParams.get("double-authentification") === "activee"
        ? "La double authentification est activée. Elle vous sera demandée à chaque connexion."
        : null;
  if (!message) return null;

  return (
    <p
      role="status"
      className="rounded-md border border-green-300 bg-green-50 p-3 text-sm text-green-800 dark:border-green-800 dark:bg-green-950 dark:text-green-300"
    >
      {message}
    </p>
  );
}
