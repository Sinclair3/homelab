# 07 Internal certificate authority

An enterprise root CA on the domain controller issuing certificates to the hypervisor, firewall and SIEM web interfaces. Case study: https://marvinsinclair.com/homelab/pki/

## Installing the CA

```powershell
Install-WindowsFeature ADCS-Cert-Authority -IncludeManagementTools
Install-AdcsCertificationAuthority -CAType EnterpriseRootCa -CACommonName "Lab Root CA" `
  -CryptoProviderName "RSA#Microsoft Software Key Storage Provider" -KeyLength 4096 `
  -HashAlgorithmName SHA256 -ValidityPeriod Years -ValidityPeriodUnits 10 -Force
```

## Design notes

* A single tier root CA is a deliberate lab trade off. In production the root would be offline, with an issuing CA below it.
* The CA private key lives on the domain controller, so losing that machine would lose the CA. This is one of the reasons for [08-backup](../08-backup).
* Certificates for the web interfaces are requested with OpenSSL and signed by the CA. Private keys stay on the system that uses them and are never published.

## Verifying a service certificate

```bash
openssl s_client -connect <SERVICE_HOST>:443 -CAfile lab-root-ca.pem </dev/null | grep -E "Verify return code|subject=|issuer="
```

A result of `Verify return code: 0 (ok)` confirms the chain.
