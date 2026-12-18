{ ... }:

{
  programs.gpg = {
    enable = true;
    # Hardening defaults adapted from the riseup.net OpenPGP Best Practices guide.
    settings = {
      # Prefer strong symmetric ciphers when *we* encrypt to others.
      personal-cipher-preferences = "AES256 AES192 AES";
      # Prefer SHA-2 family digests over the (broken) SHA-1 default.
      personal-digest-preferences = "SHA512 SHA384 SHA256";
      # Compression preference order; "Uncompressed" last as a fallback.
      personal-compress-preferences = "ZLIB BZIP2 ZIP Uncompressed";
      # Advertised preference list embedded in our key so others know what we accept.
      default-preference-list = "SHA512 SHA384 SHA256 AES256 AES192 AES ZLIB BZIP2 ZIP Uncompressed";
      # Use SHA-512 when signing keys/UIDs (default is SHA-1, which is unsafe).
      cert-digest-algo = "SHA512";
      # Hash used to mangle passphrases protecting secret keys.
      s2k-digest-algo = "SHA512";
      # Cipher used to encrypt secret keys at rest.
      s2k-cipher-algo = "AES256";
      # Force UTF-8 for UIDs and messages.
      charset = "utf-8";
      # Show full 64-bit key IDs; short IDs are trivially collidable.
      keyid-format = "0xlong";
      # When listing keys, show UID validity (helps spot untrusted UIDs).
      list-options = "show-uid-validity";
      verify-options = "show-uid-validity";
      # Always print fingerprints when listing keys -- the only safe identifier.
      with-fingerprint = true;
      # Reject signatures from subkeys that don't cross-sign their primary key.
      require-cross-certification = true;
      # Don't cache symmetric (passphrase-only) keys in the agent.
      no-symkey-cache = true;
      # Route operations through gpg-agent (required for pinentry, smartcards).
      use-agent = true;
      # Strip metadata that leaks software versions / comments from outputs.
      no-comments = true;
      no-emit-version = true;
      # Quieter CLI -- skip the copyright banner on every invocation.
      no-greeting = true;
    };
  };
}
