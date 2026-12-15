export function CodeField() {
  return (
    <div className="flex flex-col gap-1">
      <label htmlFor="code" className="text-sm font-medium">
        Code à 6 chiffres
      </label>
      <input
        id="code"
        name="code"
        inputMode="numeric"
        autoComplete="one-time-code"
        pattern="[0-9]{6}"
        maxLength={6}
        required
        className="rounded-md border border-zinc-300 px-3 py-2 tracking-widest dark:border-zinc-700 dark:bg-zinc-900"
      />
    </div>
  );
}
