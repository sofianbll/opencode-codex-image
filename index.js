// Keeps `openai/gpt-image-2` selectable on the ChatGPT (Codex) login.
// OpenCode drops catalog models marked "deprecated" before its Codex image allowlist runs,
// so the allowlisted model vanishes (anomalyco/opencode#70399). We add it back to the OpenAI
// inventory only when it is missing, so this does nothing once OpenCode fixes it.
const ID = "gpt-image-2"
const CODEX_LOGINS = ["chatgpt-browser", "chatgpt-headless"]

export default {
  id: "opencode-codex-image",
  async setup(ctx) {
    const connection = await ctx.integration.connection.active("openai")
    const credential = connection && (await ctx.integration.connection.resolve(connection))
    // shortcut: the login is read once at load; restart OpenCode after switching sign-in method.
    if (credential?.type !== "oauth" || !CODEX_LOGINS.includes(credential.methodID)) return

    await ctx.provider.transform((providers) => {
      const openai = providers.get("openai")
      if (!openai || openai.models.has(ID)) return
      // Same provider, same image API: clone a sibling image model, then point it at gpt-image-2.
      const sibling = [...openai.models.values()].find((model) => model.type === "image")
      if (!sibling) return
      providers.models.set("openai", [
        ...openai.models.values(),
        { ...sibling, id: ID, modelID: ID, name: "GPT Image 2 (Codex)" },
      ])
    })
  },
}
