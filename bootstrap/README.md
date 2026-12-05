# bootstrap: the OpenTofu state bucket

Creates the R2 bucket `krapp-tofu-state`, where every site made from
web-starter keeps its OpenTofu state (key `sites/<project_name>/terraform.tfstate`).
Run it once per Cloudflare account, before the first site.

```bash
cd ~/dev/web-starter
direnv exec . bash -c 'cd bootstrap && tofu init && tofu apply'
```

Needs `~/.config/web-starter/cloudflare.env` with a token that has
Account > Workers R2 Storage > Edit, and R2 enabled on the account (the
dashboard asks for a payment method once; state files stay far inside the
free tier).

Its own state is local (`bootstrap/terraform.tfstate`, gitignored): a bucket
cannot hold the state that creates it. If that file is lost, the bucket keeps
working; import it back with
`tofu import cloudflare_r2_bucket.state '<account_id>/krapp-tofu-state/default'`.

Applied on 2026-12-05 from the thinkpad.

## State locking

Not enabled yet: whether `use_lockfile = true` works on R2 is checked during
the first demo deploy and recorded here.
