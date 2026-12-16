import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.on("before_agent_start", async (event, ctx) => {
    const model = ctx.model;
    if (!model) return;

    const vars: Record<string, string> = {
      model: model.id,
      modelName: model.name,
      provider: model.provider,
    };

    // Unknown placeholders are left untouched
    const systemPrompt = event.systemPrompt.replace(
      /\{\{(\w+)\}\}/g,
      (match, key) => vars[key] ?? match,
    );

    return { systemPrompt };
  });
}
