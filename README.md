# Global-Scale Retail Cloud: Multi-Cloud Infrastructure as Code (IaC)

Bu proje, uluslararası bir perakende şirketinin altyapısını yüksek erişilebilirlik (HA) ve maliyet optimizasyonu prensiplerine uygun olarak **AWS** ve **Azure** platformlarına dağıtmak amacıyla tasarlanmıştır. Tüm süreç, "Infrastructure as Code" (IaC) felsefesiyle **Terraform** ve **Azure Bicep** kullanılarak kodlanmıştır.

---

## 🏗️ Mimari Tasarım ve Kaynak Seçimleri

Ödevin "Maliyet Optimizasyonu" (Free Tier) kuralı gereğince, her iki bulut ortamında da en alt seviye ve ücretsiz kotalara uygun kaynaklar tercih edilmiştir.

### 1. AWS Ortamı (Terraform)

| Bileşen | Detay |
|---|---|
| **Kullanılan Araç** | Terraform |
| **Bölge (Region)** | `us-east-1` (maliyet avantajı) |
| **Ağ (Network)** | `10.2.0.0/16` CIDR bloğuna sahip Custom VPC (Azure ile IP çakışmasını önlemek için özel olarak bu blok seçilmiştir) |
| **Alt Ağlar (Subnets)** | 2 Public (`10.2.1.0/24`, `10.2.2.0/24`), 2 Private (`10.2.3.0/24`, `10.2.4.0/24`) |
| **Sunucu Tipi (Compute)** | 2 adet `t3.micro` EC2 Instance (Ubuntu 24.04 LTS), Auto Scaling Group ile yönetilmektedir |
| **Güvenlik (Security Group)** | EC2 sunucuları yalnızca Application Load Balancer'dan (ALB) gelen trafiğe (Port 80) izin verecek şekilde dış dünyaya kapatılmıştır; dış erişim yalnızca ALB üzerinden sağlanmaktadır |

### 2. Azure Ortamı (Bicep/ARM Templates)

| Bileşen | Detay |
|---|---|
| **Kullanılan Araç** | Azure Bicep & Azure CLI |
| **Bölge (Region)** | `polandcentral` (kota ve kapasite uygunluğu) |
| **Ağ (Network)** | `10.4.0.0/16` CIDR bloğuna sahip VNet ve `10.4.1.0/24` Public Subnet |
| **Sunucu Tipi (Compute)** | `Standard_B2s_v2` (Free Tier uyumlu Ubuntu 22.04 LTS VM) |
| **Güvenlik (NSG)** | Dışarıdan yalnızca Port 80 trafiğine izin veren Network Security Group kuralları |

---

## 🚀 Projeyi Ayağa Kaldırma (Dağıtım Adımları)

Proje, Azure Cloud Shell (Bash) üzerinden, yerel bilgisayara herhangi bir araç indirmeden çalıştırılmıştır.

### Adım 1: AWS Kurulumu (Terraform)

AWS erişimi için IAM kullanıcısı (`terraform-admin`) oluşturulmuş ve Cloud Shell üzerinde `aws configure` ile yetkilendirilmiştir. State kilitlenmesi (State Lock) ve güvenlik için S3 Bucket versioning aktif edilmiştir.

```bash
cd terraform/envs/dev
terraform init
terraform apply -auto-approve
```

Dağıtım sonrası Load Balancer URL'si üzerinden web sitesine ulaşılarak gelen isteklerin farklı IP'lere dağıtıldığı test edilmiştir.

### Adım 2: Azure Kurulumu (Bicep)

Kaynak grubu oluşturulduktan sonra altyapı dağıtılmış ve Apache web sunucusu uzaktan betik (RunShellScript) ile tetiklenmiştir.

```bash
# Kaynak Grubu Oluşturma
az group create --name dual-cloud-rg-poland --location polandcentral

# Bicep ile Altyapıyı Kurma
az deployment group create \
  --resource-group dual-cloud-rg-poland \
  --template-file main.bicep \
  --parameters adminPassword='<Şifre>'

# IP Adresini Öğrenme
az network public-ip show \
  --resource-group dual-cloud-rg-poland \
  --name dual-cloud-pip \
  --query ipAddress -o tsv
```

---

## 🧹 Maliyet Yönetimi ve Temizlik (Destroy Kanıtları)

Multi-Cloud mimarilerinde kaynak israfını önlemek ve sürpriz faturalardan kaçınmak projenin en önemli parçasıdır. Kanıt ekran görüntüleri alındıktan sonra aşağıdaki komutlar ile tüm sistemler imha edilmiştir:

- **AWS İmha Komutu:** `terraform destroy -auto-approve`
- **Azure İmha Komutu:** `az group delete --name dual-cloud-rg-poland --yes --no-wait`
