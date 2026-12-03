# ICS 440 Group 11 — Academic Credential Registry

## Contents

- `contracts/AcademicCredentialRegistry.sol`: Solidity smart contract.
- `frontend/index.html`: HTML/JavaScript frontend with MetaMask, hashing, ECDSA signing, verification, revocation, and QR lookup.

## Deployed Sepolia Contract

`0x218dD05F10Ef6c5497722a289F8a890333274Cc6`

## Running the frontend

1. Install the Live Server extension in Visual Studio Code.
2. Open the folder containing `frontend/index.html`.
3. Right-click `index.html` and choose **Open with Live Server**.
4. Set MetaMask to **Sepolia Testnet**.
5. Open the page and click **Connect MetaMask**.

The registrar can issue or revoke credentials. A verifier can verify a credential by entering its ID and original data, use the QR Code Lookup extension, or use the payable verification button with a 0.0001 SepoliaETH fee. Issuance requests a separate MetaMask signature for the credential hash before submitting the blockchain transaction.

## Group parameters

- Group: 11
- Institution code: `e722fc03`
- Institution name: `KFUPM-e722fc03`
- Program: Information Systems
- Salt: `e722fc03`
