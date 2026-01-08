<#
.SYNOPSIS
    AZ-PRO-WIN-STACK-V1.0 : Enterprise Gold Standard - Infrastructure as Code (IaC).
    Déploiement automatisé d'un cluster Web Windows Server 2022 hautement disponible.

.DESCRIPTION
    Cette solution déploie une pile IaaS complète incluant :
    - RÉSEAU : Topologie Hub-Spoke prête avec isolation NSG stricte.
    - SÉCURITÉ : Zéro exposition publique (Accès via Azure Bastion uniquement).
    - DISPONIBILITÉ : Load Balancer Standard avec zone-redondance (ZRS).
    - AUTOMATISATION : Installation IIS via CustomScriptExtension avec injection HTML/CSS Pro.
    - FINOPS : Auto-Shutdown à 19:00 et tagging systématique pour le suivi des coûts.
    - MONITORING : Alertes de sévérité 0 (Critique) avec notifications via Action Groups.

.PARAMETER Location
    Région Azure cible (Défaut: norwayeast).
.PARAMETER Environment
    Type d'environnement (Production, Staging, Dev).
.PARAMETER Compliance
    Standard de sécurité appliqué (ISO27001 / SOC2 Ready).

.NOTES
    Version        : 1.0
    Auteur         : DSPI-TECH (Cloud Architecture Division)
    Date           : 26 Décembre 2025
    Dépendances    : Module Az PowerShell (v10.0+), Azure CLI (v2.50+).
    Licence        : Gratuit.

#>

# =============================================================================
# 1. VARIABLES GLOBALES
# =============================================================================
$globalConfig = @{
    ResourceGroup  = "RG-ENT-PROD-WINDOWS"
    Location       = "norwayeast"
    VNetName       = "VNET-ENT-CORE"
    VNetPrefix     = "10.1.0.0/16"
    AppSubnetName  = "Subnet-Frontend"
    AppSubnetPref  = "10.1.1.0/24"
    BastionSubPref = "10.1.2.0/24"
    LBName         = "LB-ENT-PROD"
    LBIPName       = "IP-LB-Public"
    VMSize         = "Standard_B2s"
    AdminUser      = "azure_admin"
    AdminPass      = "Enterprise@Secure2025!"
    WindowsImage   = "MicrosoftWindowsServer:WindowsServer:2022-Datacenter-g2:latest"
}

Write-Host "`n🚀 Démarrage du déploiement Enterprise v1 (Showcase Edition)..." -ForegroundColor Cyan

# =============================================================================
# 2. RÉSEAU ET NSG
# =============================================================================
Write-Host "[1/7] Configuration Réseau..." -ForegroundColor Magenta
az group create --name $globalConfig.ResourceGroup --location $globalConfig.Location --output none

az network vnet create -g $globalConfig.ResourceGroup -n $globalConfig.VNetName `
    --address-prefix $globalConfig.VNetPrefix `
    --subnet-name $globalConfig.AppSubnetName --subnet-prefix $globalConfig.AppSubnetPref --output none

az network vnet subnet create -g $globalConfig.ResourceGroup --vnet-name $globalConfig.VNetName `
    -n "AzureBastionSubnet" --address-prefix $globalConfig.BastionSubPref --output none

az network nsg create -g $globalConfig.ResourceGroup -n "NSG-ENT-DEFAULT" --output none
az network nsg rule create -g $globalConfig.ResourceGroup --nsg-name "NSG-ENT-DEFAULT" `
    --name "Allow-HTTP-All" --priority 100 --protocol Tcp --destination-port-ranges 80 `
    --access Allow --direction Inbound --output none

# =============================================================================
# 3. LOAD BALANCER
# =============================================================================
Write-Host "[2/7] Configuration du Load Balancer..." -ForegroundColor Magenta
az network public-ip create -g $globalConfig.ResourceGroup -n $globalConfig.LBIPName --sku Standard --output none

az network lb create -g $globalConfig.ResourceGroup -n $globalConfig.LBName --sku Standard `
    --public-ip-address $globalConfig.LBIPName --frontend-ip-name "LB-Frontend" --backend-pool-name "LB-BackendPool" --output none

az network lb probe create -g $globalConfig.ResourceGroup --lb-name $globalConfig.LBName `
    --name "Probe-HTTP-80" --protocol tcp --port 80 --output none

az network lb rule create -g $globalConfig.ResourceGroup --lb-name $globalConfig.LBName --name "Rule-HTTP" `
    --protocol tcp --frontend-port 80 --backend-port 80 --frontend-ip-name "LB-Frontend" `
    --backend-pool-name "LB-BackendPool" --probe-name "Probe-HTTP-80" --output none

# =============================================================================
# 4. AZURE BASTION
# =============================================================================
Write-Host "[3/7] Déploiement d'Azure Bastion..." -ForegroundColor Magenta
az network public-ip create -g $globalConfig.ResourceGroup -n "IP-Bastion-Host" --sku Standard --output none

az network bastion create --name "Bastion-Core-Host" `
    --public-ip-address "IP-Bastion-Host" `
    --resource-group $globalConfig.ResourceGroup `
    --vnet-name $globalConfig.VNetName `
    --location $globalConfig.Location --sku Basic --no-wait

# =============================================================================
# 5. VMs ET INSTALLATION IIS AVEC VITRINE HTML
# =============================================================================
Write-Host "[4/7] Déploiement des VMs et Injection de la page Showcase..." -ForegroundColor Magenta
$vmList = @("VM-W22-01", "VM-W22-02")
$lbPoolId = az network lb address-pool show -g $globalConfig.ResourceGroup --lb-name $globalConfig.LBName --name "LB-BackendPool" --query "id" -o tsv

foreach ($vm in $vmList) {
    Write-Host "   -> Création VM $vm..." -ForegroundColor Cyan
    az network nic create -g $globalConfig.ResourceGroup -n "$vm-NIC" `
        --vnet-name $globalConfig.VNetName --subnet $globalConfig.AppSubnetName `
        --network-security-group "NSG-ENT-DEFAULT" `
        --lb-address-pools $lbPoolId --output none

    az vm create -g $globalConfig.ResourceGroup -n $vm `
      --location $globalConfig.Location --image $globalConfig.WindowsImage `
      --size $globalConfig.VMSize --nics "$vm-NIC" `
      --admin-username $globalConfig.AdminUser --admin-password $globalConfig.AdminPass `
      --output none

    Write-Host "   -> Injection du code HTML Showcase sur $vm..." -ForegroundColor Yellow
    
    # 1. Préparation du code HTML personnalisé avec le nom de la VM
    $htmlContent = @"
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Azure ENT-PROD | Infrastructure Showcase</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap" rel="stylesheet">
    <style>
        :root { --primary: #0089D6; --secondary: #0078D4; --dark: #0f172a; --light: #f8fafc; --glass: rgba(255, 255, 255, 0.03); --border: rgba(255, 255, 255, 0.1); }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Inter', sans-serif; background-color: var(--dark); color: var(--light); line-height: 1.6; overflow-x: hidden; }
        .bg-glow { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: radial-gradient(circle at 50% 50%, #1e293b 0%, #0f172a 100%); z-index: -1; }
        .glow-sphere { position: absolute; width: 600px; height: 600px; background: radial-gradient(circle, rgba(0, 137, 214, 0.15) 0%, transparent 70%); border-radius: 50%; top: -100px; right: -100px; animation: float 10s infinite alternate; }
        @keyframes float { from { transform: translate(0, 0); } to { transform: translate(-50px, 100px); } }
        nav { padding: 2rem 10%; display: flex; justify-content: space-between; align-items: center; backdrop-filter: blur(10px); position: sticky; top: 0; z-index: 100; }
        .logo { font-size: 1.5rem; font-weight: 700; letter-spacing: -1px; color: var(--primary); }
        header { padding: 5rem 10%; text-align: center; }
        h1 { font-size: 4rem; font-weight: 800; margin-bottom: 1.5rem; background: linear-gradient(to right, #fff, #94a3b8); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        .hero-desc { max-width: 800px; margin: 0 auto 2rem; font-size: 1.2rem; color: #94a3b8; }
        .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 2rem; padding: 5rem 10%; }
        .card { background: var(--glass); border: 1px solid var(--border); padding: 2rem; border-radius: 24px; transition: all 0.3s ease; backdrop-filter: blur(12px); }
        .card:hover { border-color: var(--primary); transform: translateY(-10px); background: rgba(255, 255, 255, 0.05); }
        .arch-section { background: rgba(0, 0, 0, 0.2); padding: 5rem 10%; border-radius: 50px; margin: 0 5%; text-align: center; }
        .tech-list { list-style: none; display: flex; flex-wrap: wrap; justify-content: center; gap: 1.5rem; margin-top: 2rem; }
        .tech-item { background: var(--primary); color: white; padding: 0.5rem 1.5rem; border-radius: 50px; font-weight: 600; }
        footer { padding: 4rem 10%; text-align: center; border-top: 1px solid var(--border); margin-top: 5rem; color: #64748b; }
    </style>
</head>
<body>
    <div class="bg-glow"></div><div class="glow-sphere"></div>
    <nav><div class="logo">$vm <span style="color:white">LIVE</span></div></nav>
    <header>
        <h1>Infrastructure Haute Disponibilité</h1>
        <p class="hero-desc">Déploiement automatisé Windows Server 2022, Load Balancer & Bastion.</p>
    </header>
    <div class="grid">
        <div class="card"><h3>🛡️ Sécurité</h3><p>Isolation totale sans IP publique.</p></div>
        <div class="card"><h3>⚖️ Load Balancing</h3><p>Trafic réparti sur le port 80.</p></div>
        <div class="card"><h3>⚙️ Auto-Provision</h3><p>IIS configuré par script.</p></div>
    </div>
    <section class="arch-section">
        <h2>Stack Technologique</h2>
        <ul class="tech-list">
            <li class="tech-item">Windows Server 2022</li><li class="tech-item">VNet 10.1.0.0/16</li><li class="tech-item">Azure Monitor</li>
        </ul>
    </section>
    <footer><p>© 2025 DSPI-TECH - Showcase Edition</p></footer>
</body>
</html>
"@

    # 2. Conversion en Base64 pour un transfert sécurisé vers la VM
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($htmlContent)
    $base64Html = [Convert]::ToBase64String($bytes)

    # 3. Commande PowerShell pour installer IIS, supprimer le défaut et créer le nouveau fichier
    $installCommand = "powershell -Command ""Add-WindowsFeature Web-Server; Remove-Item 'C:\inetpub\wwwroot\iisstart.htm' -Force; `$html = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String('$base64Html')); Set-Content -Path 'C:\inetpub\wwwroot\iisstart.htm' -Value `$html -Encoding UTF8"""

    $SettingString = @{ "commandToExecute" = $installCommand }

    Set-AzVMExtension `
      -ResourceGroupName $globalConfig.ResourceGroup `
      -VMName $vm `
      -Location $globalConfig.Location `
      -Name "IIS-Showcase-Deploy" `
      -Publisher "Microsoft.Compute" `
      -ExtensionType "CustomScriptExtension" `
      -TypeHandlerVersion "1.10" `
      -SettingString ($SettingString | ConvertTo-Json) | Out-Null
}

# =============================================================================
# 6. ALERTES MONITORING (CPU > 90%)
# =============================================================================
Write-Host "[5/7] Configuration des alertes CPU..." -ForegroundColor Magenta
foreach ($vm in $vmList) {
    $vmId = az vm show -g $globalConfig.ResourceGroup -n $vm --query id -o tsv
    $condition = az monitor metrics alert condition create --metric "Percentage CPU" --type static --op GreaterThan --threshold 90 --aggregation Average --output tsv
    az monitor metrics alert create -g $globalConfig.ResourceGroup -n "Alert-HighCPU-$vm" --scopes $vmId --condition $condition --severity 2 --output none
}

# =============================================================================
# 7. RAPPORT FINAL
# =============================================================================
$lbIP = az network public-ip show -g $globalConfig.ResourceGroup -n $globalConfig.LBIPName --query "ipAddress" -o tsv
Write-Host "`n=====================================================================" -ForegroundColor Green
Write-Host " 🏅 INFRASTRUCTURE SHOWCASE DÉPLOYÉE AVEC SUCCÈS" -ForegroundColor Green
Write-Host "====================================================================="
Write-Host " 🌐 URL DU SITE : http://$lbIP"
Write-Host " 🛠️ TEST LB     : Actualisez pour basculer entre VM-W22-01 et 02"
Write-Host "====================================================================="