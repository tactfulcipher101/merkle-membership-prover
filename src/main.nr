use poseidon::poseidon2::Poseidon2;

// Number of levels from a leaf to the root.
// Depth 4 gives a tree with up to 16 leaves.
global TREE_DEPTH: u32 = 4;

// Hash two field elements with Poseidon2.
// This helper is used everywhere so the hashing order stays consistent.
fn hash_pair(left: Field, right: Field) -> Field {
    Poseidon2::hash([left, right], 2)
}

fn main(
    leaf: Field,
    path_elements: [Field; TREE_DEPTH],
    path_indices: [bool; TREE_DEPTH], // false = left, true = right
    root: pub Field,
) {
    // Start from the leaf and work upward until we reconstruct the root.
    let mut current = leaf;

    for i in 0..TREE_DEPTH {
        let sibling = path_elements[i];

        current = if !path_indices[i] {
            // current is the left child
            hash_pair(current, sibling)
        } else {
            // current is the right child
            hash_pair(sibling, current)
        };
    }

    // Membership is valid only if we end up at the expected root.
    assert(current == root);
}

#[test]
fn test_depth_4_membership() {
    // Simple leaf values so the tree is easy to follow by hand.
    let leaves: [Field; 16] = [
        1, 2, 3, 4,
        5, 6, 7, 8,
        9, 10, 11, 12,
        13, 14, 15, 16,
    ];

    // Build the first parent layer.
    let mut level1: [Field; 8] = [0; 8];
    for i in 0..8 {
        level1[i] = hash_pair(leaves[2 * i], leaves[2 * i + 1]);
    }

    // Build the second layer.
    let mut level2: [Field; 4] = [0; 4];
    for i in 0..4 {
        level2[i] = hash_pair(level1[2 * i], level1[2 * i + 1]);
    }

    // Build the third layer.
    let mut level3: [Field; 2] = [0; 2];
    for i in 0..2 {
        level3[i] = hash_pair(level2[2 * i], level2[2 * i + 1]);
    }

    // Final hash gives the Merkle root.
    let root = hash_pair(level3[0], level3[1]);

    // Authentication path for L0.
    let path_elements: [Field; 4] = [
        leaves[1],
        level1[1],
        level2[1],
        level3[1],
    ];

    // L0 stays on the left all the way up.
    let path_indices: [bool; 4] = [
        false,
        false,
        false,
        false,
    ];

    main(
        leaves[0],
        path_elements,
        path_indices,
        root,
    );
}

#[test(should_fail)]
fn test_wrong_root_fails() {
    let leaves: [Field; 16] = [
        1, 2, 3, 4,
        5, 6, 7, 8,
        9, 10, 11, 12,
        13, 14, 15, 16,
    ];

    let mut level1: [Field; 8] = [0; 8];
    for i in 0..8 {
        level1[i] = hash_pair(leaves[2 * i], leaves[2 * i + 1]);
    }

    let mut level2: [Field; 4] = [0; 4];
    for i in 0..4 {
        level2[i] = hash_pair(level1[2 * i], level1[2 * i + 1]);
    }

    let mut level3: [Field; 2] = [0; 2];
    for i in 0..2 {
        level3[i] = hash_pair(level2[2 * i], level2[2 * i + 1]);
    }

    let path_elements: [Field; 4] = [
        leaves[1],
        level1[1],
        level2[1],
        level3[1],
    ];

    let path_indices: [bool; 4] = [
        false,
        false,
        false,
        false,
    ];

    let wrong_root = 999999;

    main(
        leaves[0],
        path_elements,
        path_indices,
        wrong_root,
    );
}