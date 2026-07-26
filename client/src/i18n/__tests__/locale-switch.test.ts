import { beforeEach, describe, expect, it } from "vitest";
import { getT } from "../index";
import { zh } from "../zh";
import { en } from "../en";
import { useLocaleStore, type Locale } from "../../stores/locale";

/** Keys Layout / LanguageSwitcher actually resolve via dotted paths. */
const EXERCISED_KEYS = [
  "app.title",
  "nav.workspace",
  "nav.batch",
  "nav.studio",
  "nav.voices",
  "nav.history",
  "nav.settings",
  "lang.zh",
  "lang.en",
  "home.title",
  "pendingAudio.leaveConfirm",
] as const;

function dictValue(locale: Locale, key: string): string {
  const messages = locale === "zh" ? zh : en;
  const parts = key.split(".");
  let cur: unknown = messages;
  for (const part of parts) {
    cur = (cur as Record<string, unknown>)[part];
  }
  if (typeof cur !== "string") {
    throw new Error(`Expected string at ${locale}.${key}`);
  }
  return cur;
}

describe("locale switch (shipped i18n path)", () => {
  beforeEach(() => {
    // Reset to default Chinese; setLocale also updates document.documentElement.lang
    useLocaleStore.getState().setLocale("zh");
  });

  it("defaults to zh and getT matches zh dictionary", () => {
    expect(useLocaleStore.getState().locale).toBe("zh");
    for (const key of EXERCISED_KEYS) {
      expect(getT(key)).toBe(dictValue("zh", key));
    }
  });

  it("setLocale('en') makes getT return English dictionary values", () => {
    useLocaleStore.getState().setLocale("en");
    expect(useLocaleStore.getState().locale).toBe("en");
    for (const key of EXERCISED_KEYS) {
      expect(getT(key)).toBe(dictValue("en", key));
    }
  });

  it("switching zh → en → zh flips representative nav/app strings between real dicts", () => {
    const keysThatDiffer = EXERCISED_KEYS.filter(
      (key) => dictValue("zh", key) !== dictValue("en", key)
    );
    // Sanity: real dictionaries must actually differ for most UI labels
    expect(keysThatDiffer.length).toBeGreaterThan(0);
    expect(keysThatDiffer).toEqual(
      expect.arrayContaining([
        "nav.workspace",
        "nav.batch",
        "nav.studio",
        "nav.voices",
        "nav.history",
        "nav.settings",
        "home.title",
        "pendingAudio.leaveConfirm",
      ])
    );

    useLocaleStore.getState().setLocale("zh");
    for (const key of keysThatDiffer) {
      expect(getT(key)).toBe(dictValue("zh", key));
      expect(getT(key)).not.toBe(dictValue("en", key));
    }

    useLocaleStore.getState().setLocale("en");
    for (const key of keysThatDiffer) {
      expect(getT(key)).toBe(dictValue("en", key));
      expect(getT(key)).not.toBe(dictValue("zh", key));
    }

    useLocaleStore.getState().setLocale("zh");
    for (const key of keysThatDiffer) {
      expect(getT(key)).toBe(dictValue("zh", key));
    }
  });

  it("setLocale updates document.documentElement.lang", () => {
    useLocaleStore.getState().setLocale("zh");
    expect(document.documentElement.lang).toBe("zh-CN");

    useLocaleStore.getState().setLocale("en");
    expect(document.documentElement.lang).toBe("en");

    useLocaleStore.getState().setLocale("zh");
    expect(document.documentElement.lang).toBe("zh-CN");
  });

  it("persist name is voxweaver-locale (session restore contract)", () => {
    // Zustand persist options are on the store API; name is the localStorage key.
    const persistApi = (useLocaleStore as unknown as {
      persist?: { getOptions?: () => { name?: string } };
    }).persist;
    expect(persistApi?.getOptions?.().name).toBe("voxweaver-locale");
  });
});
