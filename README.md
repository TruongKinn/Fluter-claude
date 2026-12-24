# DevDeck

Project monitor, flashcards and snippets for developers. Built on
[flutter_mvvm_riverpod](https://github.com/namanh11611/flutter_mvvm_riverpod) (MIT).

## Run

```bash
cp .env.example .env   # then fill in your keys
flutter pub get
dart run easy_localization:generate -f keys -o locale_keys.g.dart --source-dir assets/translations
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Supabase setup

- Schema: `supabase/schema.sql`.
- Authentication > URL Configuration: add `com.truongkinn.devdeck://login-callback/` as a redirect URL.
- Authentication > Email templates: include `{{ .Token }}` to send a 6-digit code.
