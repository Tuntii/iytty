# What a release says if a branch is merged in each of GitHub's three ways: nothing is pushed anywhere but to a repository next to it.
set -e; b=$1; title=$2; git config --global user.name x; git config --global user.email x@example.com
npm i -g semantic-release@24 conventional-changelog-conventionalcommits@8 > /dev/null 2>&1
for how in merge squash rebase; do
  rm -rf /tmp/rel /tmp/rel.git; git init -q --bare -b main /tmp/rel.git; git clone -q . /tmp/rel; cd /tmp/rel
  git fetch -q $OLDPWD "refs/remotes/origin/*:refs/remotes/up/*"; git checkout -q -B main up/main
  case $how in
    merge) git merge -q --no-ff up/$b -m "Merge pull request #33 from Tuntii/$b" -m "$title";;
    squash) git merge -q --squash up/$b; git commit -qm "$title (#33)" -m "$(git log --reverse --format='* %B' main..up/$b)";;
    rebase) git rebase -q main up/$b; git checkout -q -B main;;
  esac
  git remote set-url origin file:///tmp/rel.git; git push -q origin main --tags; git fetch -q
  python3 - <<'P'
import re; p='release.config.mjs'; s=open(p).read(); n=re.sub(r'    \[\s*"@semantic-release/github".*?\n    \],\r?\n','',s,flags=re.S); assert n!=s; n=n.replace('    ["./tools/stamp.mjs", { path: "iytty.exe" }],\n',''); open(p,'w').write(n)
P
  echo "=== $how"; env -u GITHUB_ACTIONS -u CI NODE_PATH=$(npm root -g) semantic-release --dry-run --no-ci --repository-url file:///tmp/rel.git 2>&1 | sed 's/^\[[^]]*\] //' | grep -vE "Loaded plugin|Start step|Completed step|^$" | tail -40
  cd $OLDPWD
done
