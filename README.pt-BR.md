<div align="center">
  <img src="basedrecon_logo.png" alt="BasedRecon Logo" width="420" />

  <h3>Toolkit Modular de OSINT & Mapeamento de Superfície de Ataque</h3>

  <p>
    <img src="https://img.shields.io/badge/Ruby-3.x-CC342D?style=flat-square&logo=ruby&logoColor=white" alt="Ruby" />
    <img src="https://img.shields.io/badge/Version-1.0.2-00C853?style=flat-square" alt="Version" />
    <img src="https://img.shields.io/badge/Modules-16%20OSINT%20%2F%20Recon-1F2937?style=flat-square" alt="Modules" />
    <img src="https://img.shields.io/badge/Interface-Visual%20HUD%20%2B%20BSRConsole-00C853?style=flat-square" alt="Interface" />
  </p>

  <p>
    <a href="README.md">🇺🇸 English</a>
    |
    <a href="README.pt-BR.md">🇧🇷 Português (BR)</a>
  </p>
</div>

---

## Visão Geral

**BasedRecon** é um toolkit de OSINT em Ruby para mapeamento de superfície de ataque, feito para Red Teamers, analistas de ameaças e pesquisadores de segurança. Construído sobre uma arquitetura CLI leve, reúne **16 módulos especializados** em inteligência individual, reconhecimento corporativo, descoberta de rede/infraestrutura, inspeção web e análise de metadados de arquivos locais.

Ele pode ser operado por um **Visual HUD Menu** estruturado (padrão) ou alternado a qualquer momento para o **BSRConsole**, um shell interativo no estilo Metasploit. Em vez de depender de uma única técnica de reconhecimento, o BasedRecon combina múltiplas fontes de inteligência, bancos de dados públicos, mecanismos de busca, registros DNS e módulos de inspeção técnica para construir uma visão mais ampla dos seus alvos.

## Relatórios HTML em Tempo Real

O módulo Massive Complete Recon orquestra múltiplas operações de reconhecimento e gera um relatório HTML local e interativo (`127.0.0.1:4444`), com exportação para PDF pela caixa de impressão do navegador.

<p align="center">
  <img src="images/report.png" alt="BasedRecon HTML Report" width="100%">
</p>

## Demonstração dos Módulos
<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="images/example01.png" alt="Individual OSINT" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example02.png" alt="Corporate Recon" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example03.png" alt="Network Recon" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example04.png" alt="Recon Module" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example05.png" alt="Recon Module" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example06.png" alt="Recon Module" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example07.png" alt="Recon Module" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example08.png" alt="Recon Module" width="100%">
    </td>
  </tr>
</table>
---

## Instalação & Dependências

### Requisitos Básicos

* **Ruby** `>= 3.0`
* **Bundler** (`gem install bundler`)
* Ambiente **Linux, macOS ou Windows**
* **Conexão com a internet** para os módulos de reconhecimento online

### Configuração

```bash
git clone https://github.com/iblamemateus/basedrecon.git
cd basedrecon
ruby install.rb
```

```text
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
+                                                                      +
+  BasedRecon Install Dependencies                                     +
+  Operational System: Windows                                         +
+  Checking and installing missing dependencies.                       +
+  Recommended Linux distributions:                                    +
+      - Kali Linux                                                    +
+      - Parrot Security OS                                            +
+      - BlackArch Linux                                               +
+      - Ubuntu                                                        +
+                                                                      +
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

[*] Checking Ruby dependencies...
```

### Dependências Externas

O BasedRecon funciona de imediato para a maioria das verificações passivas de OSINT, mas instalar as ferramentas abaixo libera a extração de metadados e recursos de reconhecimento ativo:

| Dependência | Finalidade |
| :--- | :--- |
| **`exiftool`** | Necessário para o módulo **File Metadata** (`forensics/metadata`) extrair dados EXIF, autor, dispositivo e GPS |
| **`nmap`** | Habilita os hooks opcionais de varredura ativa de portas e serviços dentro do **Shodan Host Recon** (`network/shodan`) |
| **`holehe`** | Verifica se um endereço de e-mail está registrado em mais de 120 sites e serviços online, sem enviar notificações para o e-mail alvo (`individual/email`) |
| **Aviso** | O arquivo de instalação `install.rb` instala as dependências por padrão. Porém, em caso de qualquer divergência, é necessária a instalação manual (não obrigatória, mas recomendada). |

Instalação rápida das ferramentas externas:

* **Debian / Ubuntu / Kali:** `sudo apt update && sudo apt install -y libimage-exiftool-perl nmap`
* **Arch Linux:** `sudo pacman -S perl-image-exiftool nmap`
* **macOS (Homebrew):** `brew install exiftool nmap`
* **Windows (Winget):** `winget install OliverBetz.ExifTool Insecure.Nmap`

---

## Módulos

### 1. OSINT Individual & Identidade Digital

Ferramentas para descobrir informações publicamente disponíveis associadas a indivíduos e identidades digitais.

| Módulo | Descrição |
| :--- | :--- |
| **Username Recon** | Pesquisa em mais de 70 das principais redes sociais e plataformas online para identificar perfis associados a um nome de usuário. Ao encontrar, oferece pivô interativo `y/N` para o **GitHub Leaker** e o **Email Footprint**, para continuar a investigação a partir da mesma identidade. |
| **Email Footprint** | Mapeia os servidores de e-mail do domínio via registros MX, verifica contas registradas em mais de 120 sites com o `holehe`, revela commits públicos do GitHub associados ao endereço e consulta vazamentos de dados conhecidos via XposedOrNot, incluindo níveis de risco de exposição de senha por vazamento. |
| **Phone Lookup** | Extrai informações de operadora e região, avalia indicadores de VoIP/burner, consulta bancos públicos de spam e gera Google Dorks direcionadas. |
| **GitHub Leaker** | Analisa eventos públicos de push do GitHub para extrair identidades de autores de commits e endereços de e-mail presentes nos metadados, com pivô `y/N` para o **Email Footprint** quando um endereço aparece. |

### 2. Inteligência Corporativa & de Marcas

Reconhecimento corporativo voltado à identidade organizacional, descoberta de infraestrutura e obtenção de informações empresariais publicamente disponíveis.

| Módulo | Descrição |
| :--- | :--- |
| **CNPJ Corporate (BR)** | Obtém informações cadastrais de empresas brasileiras, situação federal, capital social e o Quadro de Sócios e Administradores (QSA). |
| **Corporate Identity** | Obtém informações oficiais de registro RDAP e analisa políticas DMARC para avaliar configurações de autenticação de e-mail. |
| **Admin Panel Search** | Pesquisa interfaces administrativas em websites utilizando duas wordlists integradas: Quick e Complete. |
| **ORG Dorks Generator** | Gerador interativo de Google Dorks baseado em TTY, com consultas especializadas para documentos públicos, arquivos de configuração, portais de autenticação, documentação de APIs, listagens de diretórios e muito mais. |
| **CMS & WAF Technology Inspector** | Identifica tecnologias CMS, assinaturas de WAF/CDN e cabeçalhos HTTP de segurança relacionados à OWASP que estejam ausentes, com pivô `y/N` para o **Fast Web Vuln Scanner**. |
| **Massive Complete Recon** | Pipeline automatizado de reconhecimento que combina múltiplas verificações de OSINT e infraestrutura, com um servidor local de relatórios HTML baseado em Puma. |

### 3. Reconhecimento de Rede & Infraestrutura

Descoberta de rede e inteligência de infraestrutura para mapear domínios, identificar serviços expostos e analisar informações relacionadas à rede.

| Módulo | Descrição |
| :--- | :--- |
| **Domain & Subdomains** | Mapeia registros DNS (A, MX, NS, TXT/SPF) e realiza descoberta passiva de subdomínios por Certificate Transparency e fontes externas de descoberta. Quando múltiplos alvos aparecem, você seleciona um entre o domínio principal e os subdomínios descobertos, e então faz pivô com prompts `y/N` para o **CMS & WAF Technology Inspector**, **Fast Web Vuln Scanner** e **Shodan Host Recon**. |
| **Shodan Host Recon** | Enumera portas abertas, identifica serviços e CPEs, consulta referências de vulnerabilidades pelo Shodan InternetDB e oferece um fluxo opcional de varredura ativa com Nmap. |
| **IP Geolocation & ASN** | Obtém informações de geolocalização de IP, detalhes do provedor, coordenadas geográficas e informações de ASN BGP. |
| **BSSID / MAC Inspector** | Analisa endereços BSSID/MAC para identificar fabricantes de hardware via consulta OUI e inspecionar propriedades do endereço. |
| **Fast Web Vuln Scanner** | Realiza consultas rápidas de CVEs e verifica possíveis configurações incorretas de CORS e exposição de recursos web críticos, com pivô `y/N` para o **Shodan Host Recon**. |

### 4. Análise de Metadados de Arquivos

Análise de arquivos locais para extrair informações que podem não estar visíveis de imediato para o usuário, com ExifTool.

| Módulo | Descrição |
| :--- | :--- |
| **File Metadata** | Extrai metadados EXIF, informações de autor, assinaturas de software, detalhes do dispositivo e coordenadas GPS embutidas de arquivos locais suportados. |

### 5. Utilitários & Configuração

| Módulo | Descrição |
| :--- | :--- |
| **API Key Manager** | Gerencia credenciais opcionais de APIs de terceiros, incluindo a integração com a API do Shodan. |

---

## Documentação dos Módulos

Documentação curta por módulo, cobrindo finalidade, entradas, exemplo de saída e
eventuais chaves de API necessárias, está em [`docs/`](docs/README.md). Cobertos até agora:

- [Username Recon](docs/individual-username.md)
- [IP Geolocation & ASN](docs/network-ip.md)
- [Shodan Host Recon](docs/network-shodan.md)

---

## Uso

### Modo Visual HUD (Padrão)

```bash
ruby bin/basedrecon
```

> **Dica:** Chaves de API opcionais de terceiros (como a do Shodan) podem ser configuradas diretamente pelo **API Key Manager** dentro do Visual HUD menu.

### Flags da CLI

| Flag | Descrição |
| :--- | :--- |
| *(nenhuma)* | Abre o **Visual HUD Menu** interativo |
| `-c`, `--console` | Abre o **Console Interativo (`BSRConsole`)** |
| `-h`, `--help` | Exibe a ajuda de uso e a visão geral dos módulos |
| `-v`, `--version` | Exibe a versão atual |

---

## Console Interativo (`BSRConsole`)

Para fluxos mais rápidos e pivôs ágeis entre módulos, o BasedRecon inclui o **BSRConsole**, um shell interativo leve no estilo Metasploit. Seu `TARGET` persiste ao trocar de módulo, permitindo encadear múltiplas verificações de OSINT sem redigitar as entradas, e você pode voltar ao Visual HUD a qualquer momento com `run menu`.

<table align="center">
  <tr>
    <td align="center" width="33%">
      <img src="images/console01.png" alt="BSRConsole" width="100%">
    </td>
    <td align="center" width="33%">
      <img src="images/console02.png" alt="BSRConsole" width="100%">
    </td>
    <td align="center" width="33%">
      <img src="images/console03.png" alt="BSRConsole" width="100%">
    </td>
  </tr>
</table>

### Inicialização

```bash
ruby bin/basedrecon --console
```

### Pivô entre Módulos & Clareza da Saída

Recon raramente para em um único módulo. O BSRConsole suporta **encadeamento interativo de módulos**: quando um módulo termina e existe um próximo passo natural, ele pergunta antes de seguir. Todo pivô é um prompt `y/N`, então nada roda sem a sua aprovação:

- **Username Recon** faz pivô para o **GitHub Leaker** e o **Email Footprint** quando um perfil ou endereço aparece.
- **Domain & Subdomains** termina com a **seleção de alvo** entre o domínio principal e cada subdomínio descoberto, e então oferece pivô do alvo selecionado para o **CMS & WAF Technology Inspector**, **Fast Web Vuln Scanner** (com o alvo reescrito como URL `https://` completa) e **Shodan Host Recon**.

A clareza da saída é responsabilidade do **`UiFormat`**, a camada de formatação compartilhada entre os módulos. Ela mantém os resultados legíveis durante execuções longas com duas regras: dicas explicativas concisas impressas sob achados e seções importantes, para que nenhum valor bruto fique sem contexto, e destaque de alto contraste reservado para achados críticos ou erros, para que o que importa salte aos olhos no momento em que aparece.

### Exemplo: Pivô a partir de Domínio

```text
basedrecon (network) [target domain (e.g. company.com)]> juice-shop.herokuapp.com

[*] Starting Domain Recon for: juice-shop.herokuapp.com
    ↳ Enumerates core DNS records and passive subdomains before pivoting into web/network modules.

[1/2] - DNS RECORDS
    ↳ Network baseline: shows where the host resolves along with mail and security policies.
[+] IPv4 (A)     : 75.2.17.243, 166.117.24.213, 166.117.220.134, 166.117.223.131
    ↳ Primary IPv4 addresses; multiple IPs often indicate a CDN, load balancer, or Anycast.

[2/2] - SUBDOMAINS
    ↳ Subdomains gathered from passive sources (crt.sh and HackerTarget); useful secondary targets.
[!] No subdomains found (all sources responded).

[?] Pivot options available for juice-shop.herokuapp.com:
    ↳ WebInspector = headers/WAF/CMS | VulnSpider = exposures/CORS/CVEs | ShodanHost = ports/services.
[>] Pivot to WebInspector (juice-shop.herokuapp.com)? [y/N]: y

[*] Pivoting to WebInspector for: juice-shop.herokuapp.com

[*] Inspecting https://juice-shop.herokuapp.com...

[1/3] WAF Detection
[-] No known WAF detected.

[2/3] CMS Detection
[*] Detecting CMS for https://juice-shop.herokuapp.com:
[-] Unknown CMS.

[3/3] OWASP Headers
[*] Checking OWASP Security Headers for https://juice-shop.herokuapp.com:
[-] Strict-Transport-Security : Missing
[-] Content-Security-Policy : Missing
[+] X-Frame-Options : SAMEORIGIN
[+] X-Content-Type-Options : nosniff
[-] Referrer-Policy : Missing
[+] Permissions-Policy : payment=(self)
[!] Info Leak (server) : Heroku

──────────────────────────────────────────────────────────────
[>] Pivot to VulnSpider (https://juice-shop.herokuapp.com)? [y/N]: y

[*] Pivoting to VulnSpider for: https://juice-shop.herokuapp.com

[RAPID VULN MODE] Launching targeted exposure & CVE checks on juice-shop.herokuapp.com...

[1/3] - SOFTWARE FINGERPRINT & CVE LOOKUP
[+] Server Header   : Heroku
[+] X-Powered-By    : Hidden

[2/3] - CRITICAL FILE & ENDPOINT EXPOSURE
[!] [INFO] Security Policy Disclosure  : https://juice-shop.herokuapp.com/.well-known/security.txt

[3/3] - CORS MISCONFIGURATION CHECK
[!] PERMISSIVE CORS    : Access-Control-Allow-Origin is set to wildcard (*)

──────────────────────────────────────────────────────────────
[>] Pivot to ShodanHost (juice-shop.herokuapp.com)? [y/N]: n
--------------------------------------------------
```

### Comandos do Console

| Comando | Descrição |
| :--- | :--- |
| `modules` | Lista todos os 16 módulos de OSINT & recon com números de índice |
| `use <path \| #>` | Carrega um módulo pelo caminho (ex.: `individual/github`) ou pelo índice (ex.: `use 4`) |
| `set TARGET <value>` | Define o valor do alvo (mantido entre trocas de módulo) |
| `options` | Exibe o módulo carregado, o `TARGET` atual e o formato de entrada esperado |
| `run` / `exploit` | Executa o módulo ativo |
| `run menu` / `menu` | Abre o Visual HUD Menu |
| `back` | Descarrega o módulo ativo |
| `clear` | Limpa a tela do terminal |
| `exit` / `quit` | Sai do BasedRecon |

---

## Aviso Legal

O BasedRecon é feito estritamente para **fins educacionais, avaliações de segurança autorizadas e pesquisa defensiva**. O desenvolvedor não assume nenhuma responsabilidade por uso indevido, danos ou violações de privacidade resultantes do uso desta ferramenta. Você é o único responsável pelas suas próprias ações e concorda em operar dentro dos limites legais aplicáveis.

---

## Autor

<div align="center">
  <br>
  <p>
    <code>Author <b><a href="https://github.com/iblamemateus">Matheus Vasconcelos</a></b> (@iblamemateus)</code><br>
    <code>IG: <b><a href="https://www.instagram.com/teusmann/">@teusmann</a></b></code>
  </p>
  <sub>Beyond the Surface. Into the Intelligence.</sub>
</div>
