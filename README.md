# Merkle Membership Prover

A simple Merkle membership proof circuit built in **Noir** using **Poseidon2**. This project was built to understand how Merkle trees, authentication paths, and membership proofs work before moving on to more advanced zero-knowledge applications.

Rather than relying on existing implementations, this project builds a complete Merkle tree inside the test suite, generates an authentication path, and verifies membership by reconstructing the root from the supplied proof.

---

## What is a Merkle Membership Proof?

A Merkle tree is a binary tree where:

- Leaves contain hashed data.
- Every parent node is the hash of its two children.
- The topmost hash is called the **Merkle root**.

To prove that a leaf belongs to the tree, you don't need to reveal the entire tree. Instead, you provide:

- the leaf,
- the sibling hash at every level,
- whether the current node is on the left or right,
- and the public Merkle root.

The verifier recomputes the hashes level by level until reaching the root. If the reconstructed root matches the public root, the proof is valid.

---

## Project Structure

```
.
├── src/
│   └── main.nr          # Merkle membership circuit
├── Nargo.toml
└── README.md
```

---

## Circuit Inputs

### Private Inputs

- `leaf` — the value being proven
- `path_elements` — sibling hashes along the authentication path
- `path_indices` — indicates whether the current node is the left or right child at each level

### Public Input

- `root` — the expected Merkle root

The circuit starts from the leaf, walks up the tree by hashing with each sibling in the correct order, and finally checks that the reconstructed root matches the public root.

---

## Hash Function

This project uses **Poseidon2**, which is designed specifically for finite-field arithmetic and zero-knowledge circuits.

Unlike SHA-256 or Keccak, Poseidon requires significantly fewer constraints inside zk circuits, making it much more efficient for proving systems.

---

## Tests

The project includes two tests.

### Valid Membership

Builds a complete depth-4 Merkle tree (16 leaves), computes the authentication path for the first leaf, and verifies that the reconstructed root matches the expected root.

### Invalid Membership

Uses the same authentication path but replaces the correct root with an incorrect value. The circuit is expected to fail, ensuring invalid proofs cannot be accepted.

---

## Running the Project

Clone the repository:

```bash
git clone https://github.com/tactfulcipher101/merkle-membership-prover.git
cd merkle-membership-prover
```

Run the tests:

```bash
nargo test
```

Format the project:

```bash
nargo fmt
```

Compile the circuit:

```bash
nargo compile
```

---

## Concepts Practiced

- Merkle Trees
- Merkle Roots
- Membership Proofs
- Authentication Paths
- Poseidon2 Hash Function
- Public vs Private Inputs
- Noir Circuits
- Zero-Knowledge Fundamentals

---

## What I Learned

Building this project helped me understand:

- how Merkle trees are constructed level by level,
- how authentication paths are generated,
- why sibling ordering matters when hashing,
- how a verifier reconstructs a Merkle root,
- why Poseidon is preferred over traditional hash functions inside zk circuits,
- and how these concepts are represented in Noir.

---

## Future Improvements

Some ideas for extending this project include:

- Generate authentication paths automatically.
- Support arbitrary tree depths.
- Read leaves from external inputs.
- Add sparse Merkle tree support.
- Verify proofs inside a Solidity smart contract.

---

## Resources

- Noir Documentation
- Poseidon Library
- RareSkills Zero-Knowledge Articles

---

## License

MIT
