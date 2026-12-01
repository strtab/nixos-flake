let
  user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOE8FCD8GETUNO78+CXBzue+n2mgQ5lkH/24XX87BuSR";
  users = [ user ];

  moonveil = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGAhJy+OfWazsteSTxKFbA8puZQKnIAu+SMdFA2zUg7i";
  systems = [ moonveil ];
in
{
  "secrets/naiveproxy.age".publicKeys = systems ++ users;
  "secrets/hysteria.age".publicKeys = systems ++ users;
  "secrets/git-credentials.age".publicKeys = systems ++ users;
  "secrets/mail/goimapnotify.age".publicKeys = systems ++ users;
  "secrets/mail/aerc-accounts.age".publicKeys = systems ++ users;
  "secrets/mail/isyncrc.age".publicKeys = systems ++ users;
  "secrets/mail/notmuch.age".publicKeys = systems ++ users;
  "secrets/pi/auth.age".publicKeys = systems ++ users;
  "secrets/pi/keyrouter.age".publicKeys = systems ++ users;
  "secrets/borgbackup/keyfile.age".publicKeys = systems ++ users;
  "secrets/borgbackup/passphrase.age".publicKeys = systems ++ users;
  "secrets/hf-token.age".publicKeys = systems ++ users;
}
