# Dotfiles

Настройки mise и Zsh для macOS и Linux.

## Zsh, Oh My Zsh и Ghostty

Для настройки нужны `mise`, `make` и `git`. Выполни команду из корня репозитория от своего пользователя.

```sh
make terminal
```

На Ubuntu 26.04 mise установит Zsh и Ghostty из APT, подключит Oh My Zsh с темой Spaceship и плагинами `git` и `zsh-autosuggestions`, затем назначит Zsh оболочкой входа. Для установки пакетов и смены оболочки может понадобиться пароль. Команда не запускает установку браузеров и остальных программ из `make setup`.

**Выйди из сеанса и войди снова**, чтобы обновилась переменная `$SHELL`. Нажми Ctrl+Alt+T. В Ubuntu за выбор Ghostty отвечает `~/.config/xdg-terminals.list`. В новом окне проверь настройки.

```sh
echo "$SHELL"                   # /usr/bin/zsh или /bin/zsh
whence -w omz                   # omz: function
xdg-terminal-exec --print-id    # com.mitchellh.ghostty.desktop
```

На macOS используется системный Zsh, а Ghostty устанавливается через Homebrew. Настройка терминала по умолчанию через XDG относится только к Linux.

## Доступ к GitHub по SSH на новой машине

Для каждой машины создай отдельную пару ключей. В [инструкции GitHub](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent) для нового ключа используется ECDSA P-384.

### 1. Создай ключ с парольной фразой

Проверь, какие ключи уже есть на машине.

```sh
mkdir -p ~/.ssh
chmod 700 ~/.ssh
ls -la ~/.ssh
```

Если `id_ecdsa` или `id_ecdsa.pub` уже существует, выбери другое имя, например `id_ecdsa_github`, и замени `id_ecdsa` во всех шагах ниже. Существующие ключи не перезаписывай.

Замени `you@example.com` на адрес из своего профиля GitHub. Можно использовать адрес `noreply` из [настроек почты](https://github.com/settings/emails). Он будет виден в комментарии к публичному ключу.

```sh
ssh-keygen -t ecdsa -b 384 -f ~/.ssh/id_ecdsa -C "you@example.com"
```

На запрос `Enter passphrase` введи длинную уникальную парольную фразу и повтори её для подтверждения. **Не оставляй фразу пустой.** При вводе символы не отображаются.

### 2. Настрой ssh-agent

Выполни этот блок в текущем терминале. Он запускает агент, только если `ssh-add` не может связаться с ним (код 2). Если агент запущен, но в нём пока нет ключей, второй экземпляр не нужен.

```sh
ssh-add -l >/dev/null 2>&1 || {
  if [ "$?" -eq 2 ]; then
    eval "$(ssh-agent -s)"
  fi
}
```

Создай `~/.ssh/config`, если его ещё нет, и добавь блок для GitHub перед общим блоком `Host *`. Если `Host github.com` уже есть, обнови его.

```sshconfig
Host github.com
  AddKeysToAgent yes
  IdentityFile ~/.ssh/id_ecdsa
```

**macOS 12 и новее.** Добавь строку `UseKeychain yes` внутрь блока `Host github.com`. Затем загрузи ключ через системный `ssh-add` и введи парольную фразу, чтобы сохранить её в Связке ключей.

```sh
/usr/bin/ssh-add --apple-use-keychain ~/.ssh/id_ecdsa
```

**Linux.** Загрузи ключ в агент и введи парольную фразу.

```sh
ssh-add ~/.ssh/id_ecdsa
```

Если агент запущен вручную, он доступен в текущем терминале и его дочерних процессах. В новом сеансе без системного агента повтори запуск агента. Благодаря `AddKeysToAgent yes` при первом подключении SSH запросит фразу и добавит ключ в агент.

### 3. Добавь публичный ключ в GitHub

Скопируй всю строку из файла с расширением `.pub`.

```sh
cat ~/.ssh/id_ecdsa.pub
```

Открой [GitHub → Settings → SSH and GPG keys](https://github.com/settings/keys), нажми **New SSH key**, укажи название машины, выбери **Authentication Key**, вставь строку в **Key** и нажми **Add SSH key**.

**Приватный ключ `~/.ssh/id_ecdsa` и парольную фразу храни только у себя.** Не добавляй их в репозиторий.

### 4. Проверь подключение

```sh
ssh-add -l
ssh -T git@github.com
```

Первая команда должна показать отпечаток ключа. При первом подключении сверь отпечаток **сервера** с [официальными отпечатками GitHub](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints). Вводи `yes` только при совпадении.

При успехе GitHub поприветствует тебя по имени пользователя и сообщит, что не предоставляет доступ к командной оболочке. Даже при успешной [проверке подключения](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection) команда возвращает код `1`.

Для работы через SSH используй адрес репозитория вида `git@github.com:OWNER/REPO.git`.
