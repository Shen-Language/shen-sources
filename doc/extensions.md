# Extensions

Starting with release 22.0, the distribution includes some extensions that
ports can opt-in to include. These are located in the `extensions/` directory
and documented in `doc/extensions/<extension-name>.md`.

Follow the instructions on the documentation file of each extension
on how to integrate them.

The experimental [namespaces](extensions/namespaces.md) extension adds prefix
renaming and scoped externals using [source-form hooks](source-forms.md).

The [source positions](extensions/source-positions.md) extension reads source
with where each list and atom was, for tools that report on it.
