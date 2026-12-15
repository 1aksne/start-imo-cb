import { describe, expect, it } from "vitest";

import { HOME_PATH, isPublicPath, safeRedirectPath } from "./routes";

describe("isPublicPath", () => {
  it("accepts the public pages", () => {
    expect(isPublicPath("/")).toBe(true);
    expect(isPublicPath("/connexion")).toBe(true);
    expect(isPublicPath("/mot-de-passe-oublie")).toBe(true);
    expect(isPublicPath("/auth/confirm")).toBe(true);
  });

  it("treats every other page as private", () => {
    expect(isPublicPath("/espace")).toBe(false);
    expect(isPublicPath("/nouveau-mot-de-passe")).toBe(false);
    expect(isPublicPath("/connexion/autre")).toBe(false);
    expect(isPublicPath("/anything")).toBe(false);
  });
});

describe("safeRedirectPath", () => {
  it("keeps in-app paths with their query string", () => {
    expect(safeRedirectPath("/espace")).toBe("/espace");
    expect(safeRedirectPath("/espace/baux?statut=actif")).toBe("/espace/baux?statut=actif");
  });

  it("falls back to the home page for empty or invalid values", () => {
    expect(safeRedirectPath(undefined)).toBe(HOME_PATH);
    expect(safeRedirectPath(null)).toBe(HOME_PATH);
    expect(safeRedirectPath("")).toBe(HOME_PATH);
    expect(safeRedirectPath("espace")).toBe(HOME_PATH);
  });

  it("blocks redirects to other websites", () => {
    expect(safeRedirectPath("https://evil.example")).toBe(HOME_PATH);
    expect(safeRedirectPath("//evil.example")).toBe(HOME_PATH);
    expect(safeRedirectPath("/\\evil.example")).toBe(HOME_PATH);
  });

  it("does not send the user back to the login page", () => {
    expect(safeRedirectPath("/connexion")).toBe(HOME_PATH);
    expect(safeRedirectPath("/connexion?next=/espace")).toBe(HOME_PATH);
  });
});
