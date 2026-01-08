# 🌐 Azure Enterprise Infrastructure

![Azure](https://img.shields.io/badge/Cloud-Microsoft%20Azure-0089D6?style=flat&logo=microsoftazure)
![PowerShell](https://img.shields.io/badge/Automation-PowerShell-5391FE?style=flat&logo=powershell)
![Windows Server](https://img.shields.io/badge/OS-Windows_Server_2022-0078D4?style=flat&logo=windows)
![IIS](https://img.shields.io/badge/Web_Server-IIS_10-007BB8?style=flat&logo=internetexplorer)
![Bastion](https://img.shields.io/badge/Security-Azure_Bastion-0078D4?style=flat)
![Load Balancer](https://img.shields.io/badge/Network-Load_Balancer_Standard-008AD7?style=flat)
![Monitoring](https://img.shields.io/badge/Monitoring-Azure_Monitor_Alerts-FCD116?style=flat&logo=databricks)

> **Infrastructure as Code (IaC)** permettant de déployer un cluster web Windows sécurisé derrière un Load Balancer avec un accès d'administration via Azure Bastion.

---

## 📋 Présentation du Projet

Ce projet automatise le déploiement d'une infrastructure **IaaS (Infrastructure as a Service)** hautement disponible et sécurisée sur **Microsoft Azure**.

## 🏗️ Architecture

![Schéma de l’architecture Azure](images/Architecture_Projet.png)

L’architecture repose sur un **cluster de serveurs Windows Server 2022** isolés d’Internet, accessibles uniquement via un point de passage sécurisé (**Azure Bastion**) et exposés via un **Azure Load Balancer**.

---

## 🎯 Objectifs Clés

- 🔐 **Sécurité maximale**  
  Aucune adresse IP publique sur les serveurs applicatifs.

- ⚖️ **Haute disponibilité**  
  Répartition de charge automatisée pour le trafic Web.

- 📊 **Surveillance proactive**  
  Alertes automatiques en cas de saturation CPU.

- 🤖 **Zéro configuration manuelle**  
  Installation automatique de IIS via **Custom Script Extension**.

---

## 🏗️ Architecture Technique

### 1️⃣ Réseau (VNet & Subnets)

- **Espace d’adressage** : `10.1.0.0/16`
- **Subnet Frontend** (`10.1.1.0/24`)  
  Héberge les machines virtuelles applicatives.
- **AzureBastionSubnet** (`10.1.2.0/24`)  
  Dédié exclusivement au service Azure Bastion.

---

### 2️⃣ Sécurité & Accès

- **Azure Bastion**  
  Connexion RDP sécurisée via le portail Azure sur **HTTPS/443**, sans exposer le port **3389** sur Internet.

- **Network Security Group (NSG)**  
  Filtrage strict autorisant uniquement le port **80 (HTTP)** en entrée vers le Load Balancer.

---

### 3️⃣ Compute (Machines Virtuelles)

- **OS** : Windows Server 2022 Datacenter G2
- **Provisioning** :
  - `VM-W22-01`
  - `VM-W22-02`
- **Post-installation** :
  - Installation automatique du rôle **Web-Server (IIS)**
  - Génération d’une page d’accueil personnalisée affichant le **nom du serveur** (test du load balancing)

---

### 4️⃣ Load Balancing

- **SKU** : Standard (performance et sécurité accrues)
- **Health Probe** :
  - Port : 80
  - Fréquence : toutes les 15 secondes

---

## 🚀 Guide de Déploiement

### 🔧 Prérequis

- Un compte Azure avec une souscription active
- **Azure CLI** installé ou utilisation d’**Azure Cloud Shell**
- Module **Az PowerShell** installé :

```
Install-Module -Name Az

```

## ▶️ Installation

1. Ouvrez votre terminal **PowerShell**
2. Connectez-vous à Azure :
   ```
   Connect-AzAccount
   
   ```
- Copiez et collez le script `Deploy.ps1` qui se trouve dans le dossier Scripts du projet.  
- Modifiez si nécessaire les variables **$globalConfig** :
  - Localisation
  - Mot de passe administrateur
- Exécutez le script

---

## 📊 Monitoring & Maintenance

Le projet inclut une règle **Azure Monitor** :

- **Métrique** : Percentage CPU
- **Seuil** : > 90 % sur une période de 5 minutes
- **Sévérité** : 2 (Warning)
- **Action** :
  Une alerte est générée dans le tableau de bord **Azure Monitor** si un serveur est surchargé.

---

## 🛡️ Sécurité & Conformité

| Composant | Méthode de sécurisation                             |
| --------- | --------------------------------------------------- |
| Gestion   | Accès via Azure Bastion (MFA supporté par Azure AD) |
| Réseau    | Isolation complète (aucune IP publique sur les VMs) |
| Trafic    | NSG limitant l’accès au port 80 uniquement          |
| Stockage  | Disques managés chiffrés par défaut                 |

---

## 🛠️ Maintenance & Évolutions Futures

- [ ] Intégration d’un certificat **SSL/TLS** sur le Load Balancer (port 443)
- [ ] Mise en place d’un **Action Group** (notifications Email / SMS)
- [ ] Configuration d’un **compte de stockage** pour les journaux de diagnostic

---

## 🏗️ Résultat

### 🖥️ VM-1

![Capture d’écran de la machine virtuelle VM-1](images/VM-W22-01.png)

### 🖥️ VM-2

![Capture d’écran de la machine virtuelle VM-2](images/VM-W22-02.png)

## 👨‍💻 Auteur & Version

- **Développé par** : DSPI-TECH
- **Version** : 1.0
- **Date** : Décembre 2025

## Supprimer les ressources 

   ```
az group delete -n RG-ENT-PROD-WINDOWS

   ```
