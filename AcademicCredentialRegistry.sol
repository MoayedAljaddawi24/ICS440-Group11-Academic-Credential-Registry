// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract AcademicCredentialRegistry {
    string public constant INSTITUTION_NAME = "KFUPM-e722fc03";
    string public constant INSTITUTION_CODE = "e722fc03";
    string public constant ASSIGNED_PROGRAM = "Information Systems";

    address public immutable registrar;
    uint256 public constant VERIFICATION_FEE = 0.0001 ether;

    struct Credential {
        bytes32 credentialHash;
        bytes signature;
        address holder;
        uint256 issuedAt;
        bool revoked;
        bool exists;
    }

    mapping(string => Credential) private credentials;

    event CredentialIssued(
        string indexed credentialId,
        bytes32 credentialHash,
        address indexed holder,
        uint256 issuedAt
    );

    event CredentialRevoked(
        string indexed credentialId,
        uint256 revokedAt
    );

    modifier onlyRegistrar() {
        require(msg.sender == registrar, "Only registrar can perform this action");
        _;
    }

    constructor() {
        registrar = msg.sender;
    }

    function issueCredential(
        string calldata credentialId,
        bytes32 credentialHash,
        address holder
        , bytes calldata signature
    ) external onlyRegistrar {
        require(bytes(credentialId).length > 0, "Credential ID is required");
        require(credentialHash != bytes32(0), "Credential hash is required");
        require(holder != address(0), "Invalid holder address");
        require(signature.length == 65, "Invalid signature");
        require(!credentials[credentialId].exists, "Credential already exists");
        require(_recoverSigner(credentialHash, signature) == registrar, "Invalid registrar signature");

        credentials[credentialId] = Credential({
            credentialHash: credentialHash,
            signature: signature,
            holder: holder,
            issuedAt: block.timestamp,
            revoked: false,
            exists: true
        });

        emit CredentialIssued(
            credentialId,
            credentialHash,
            holder,
            block.timestamp
        );
    }

    function revokeCredential(string calldata credentialId) external onlyRegistrar {
        require(credentials[credentialId].exists, "Credential does not exist");
        require(!credentials[credentialId].revoked, "Credential already revoked");

        credentials[credentialId].revoked = true;
        emit CredentialRevoked(credentialId, block.timestamp);
    }

    function verifyCredential(
        string calldata credentialId,
        bytes32 presentedHash
    ) external view returns (bool valid, string memory status) {
        return _verifyCredential(credentialId, presentedHash);
    }

    function verifyCredentialWithFee(
        string calldata credentialId,
        bytes32 presentedHash
    ) external payable returns (bool valid, string memory status) {
        require(msg.value >= VERIFICATION_FEE, "Verification fee required");
        uint256 excess = msg.value - VERIFICATION_FEE;
        if (excess > 0) payable(msg.sender).transfer(excess);
        payable(registrar).transfer(VERIFICATION_FEE);
        return _verifyCredential(credentialId, presentedHash);
    }

    function _verifyCredential(string memory credentialId, bytes32 presentedHash)
        internal view returns (bool valid, string memory status)
    {
        Credential memory credential = credentials[credentialId];
        if (!credential.exists) return (false, "Not found");
        if (credential.revoked) return (false, "Revoked");
        if (credential.credentialHash != presentedHash) return (false, "Hash mismatch");
        if (_recoverSigner(credential.credentialHash, credential.signature) != registrar) return (false, "Invalid issuer signature");
        return (true, "Authentic and active");
    }

    function verifyIssuerSignature(string calldata credentialId)
        external view returns (bool)
    {
        Credential memory credential = credentials[credentialId];
        return credential.exists && _recoverSigner(credential.credentialHash, credential.signature) == registrar;
    }

    function _recoverSigner(bytes32 messageHash, bytes memory signature)
        internal pure returns (address)
    {
        require(signature.length == 65, "Invalid signature length");
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
        if (v < 27) v += 27;
        bytes32 prefixedHash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", messageHash));
        return ecrecover(prefixedHash, v, r, s);
    }

    function getCredentialDetails(string calldata credentialId)
        external
        view
        returns (
            bytes32 credentialHash,
            bytes memory signature,
            address holder,
            uint256 issuedAt,
            bool revoked,
            bool exists
        )
    {
        Credential memory credential = credentials[credentialId];
        return (
            credential.credentialHash,
            credential.signature,
            credential.holder,
            credential.issuedAt,
            credential.revoked,
            credential.exists
        );
    }
}
