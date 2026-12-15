import type { Metadata } from "next";

import { EnrollForm } from "./enroll-form";

export const metadata: Metadata = {
  title: "Activer la double authentification — START IMMO CB",
};

export default function MfaEnrollPage() {
  return (
    <>
      <h1 className="text-2xl font-semibold tracking-tight">Activer la double authentification</h1>
      <p className="text-sm text-zinc-600 dark:text-zinc-400">
        Pour protéger les données de la SCI, le compte de gestion demande, en plus du mot de passe,
        un code à usage unique généré par une application sur votre téléphone.
      </p>
      <EnrollForm />
    </>
  );
}
