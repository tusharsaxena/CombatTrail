# Decisions: LibKa0s v1.141.0 -> v1.142.0

No interview was held. The run's brief, under the owner's pre-approval of the pre-release check's remediations,
was payload only: adopt no new surface.

| Candidate | Decision | Why |
|---|---|---|
| Call-out Opacity, Tag line scale, Fade-out duration | Delivered on the copy (class A) | The host registers `SchemaRows`; no code change. Smoke rows with blank Results added by PRR2-SMOKE |
| Toast opacity (`d.alpha`, `SetAlpha`) | Deferred | To the next settings coverage pass; no issue filed |
| Toast sound channel (`d.channel`) | Deferred | To the next settings coverage pass; no issue filed |
