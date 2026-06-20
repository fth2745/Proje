# Global-Scale Retail Cloud: Multi-Cloud Infrastructure as Code (IaC)

Bu proje, uluslararası bir perakende şirketinin altyapısını yüksek erişilebilirlik (HA) ve maliyet optimizasyonu prensiplerine uygun olarak AWS ve Azure platformlarına dağıtmak amacıyla tasarlanmıştır. Tüm süreç, "Infrastructure as Code" (IaC) felsefesiyle Terraform ve Azure Bicep kullanılarak kodlanmıştır.

## 🏗️ Mimari Tasarım ve Kaynak Seçimleri

Ödevin "Maliyet Optimizasyonu" (Free Tier) kuralı gereğince, her iki bulut ortamında da en alt seviye ve ücretsiz kotalara uygun kaynaklar tercih edilmiştir.

### 1. AWS Ortamı (Terraform)
* **Kullanılan Araç:** Terraform
* **Bölge (Region):** `us-east-1` (Maliyet avantajı)
* [cite_start]**Ağ (Network):** `10.2.0.0/16` CIDR bloğuna sahip Custom VPC[cite: 84]. (Azure ile IP çakışmasını önlemek için özel olarak bu blok seçilmiştir).
* [cite_start]**Alt Ağlar (Subnets):** 2 Public (`10.2.1.0/24`, `10.2.2.0/24`), 2 Private (`10.2.3.0/24`, `10.2.4.0/24`)[cite: 318, 319].
* [cite_start]**Sunucu Tipi (Compute):** 2 Adet `t3.micro` EC2 Instance (Ubuntu 24.04 LTS)[cite: 178, 183]. [cite_start]Auto Scaling Group ile yönetilmektedir[cite: 274, 275].
* [cite_start]**Güvenlik (Security Group):** EC2 sunucuları sadece Application Load Balancer'dan (ALB) gelen trafiğe (Port 80) izin verecek şekilde dış dünyaya kapatılmıştır[cite: 204, 205, 208, 214]. [cite_start]Dış erişim sadece ALB üzerinden sağlanmaktadır[cite: 93, 94].

### 2. Azure Ortamı (Bicep/ARM Templates)
* **Kullanılan Araç:** Azure Bicep & Azure CLI
* **Bölge (Region):** `polandcentral` (Kota ve kapasite uygunluğu).
* [cite_start]**Ağ (Network):** `10.4.0.0/16` CIDR bloğuna sahip VNet ve `10.4.1.0/24` Public Subnet[cite: 453, 460, 463].
* [cite_start]**Sunucu Tipi (Compute):** `Standard_B2s_v2` (Free Tier uyumlu Ubuntu 22.04 LTS VM)[cite: 513].
* [cite_start]**Güvenlik (NSG):** Dışarıdan sadece Port 80 trafiğine izin veren Network Security Group kuralları[cite: 426, 427, 439, 440].

---

## 🚀 Projeyi Ayağa Kaldırma (Dağıtım Adımları)

Proje, Azure Cloud Shell (Bash) üzerinden, yerel bilgisayara herhangi bir araç indirmeden çalıştırılmıştır.

### Adım 1: AWS Kurulumu (Terraform)
[cite_start]AWS erişimi için IAM kullanıcısı (`terraform-admin`) oluşturulmuş [cite: 106, 107] [cite_start]ve Cloud Shell üzerinde `aws configure` ile yetkilendirilmiştir[cite: 121, 122]. [cite_start]State kilitlenmesi (State Lock) ve güvenlik için S3 Bucket versioning aktif edilmiştir[cite: 137, 138, 158].

```bash
cd terraform/envs/dev
terraform init
terraform apply -auto-approve
