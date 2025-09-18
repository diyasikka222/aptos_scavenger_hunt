module scavenger_hunt::hunt {
    use std::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_std::simple_map::{Self, SimpleMap};

    struct Hunt has store {
        creator: address,
        clue_hash: vector<u8>,
        prize_amount: u64,
        is_active: bool,
        winner: address,
    }

    struct HuntStore has key {
        hunts: SimpleMap<u64, Hunt>,
        next_hunt_id: u64,
        prize_pool: u64,
    }

    const E_NOT_INITIALIZED: u64 = 1;
    const E_HUNT_NOT_FOUND: u64 = 2;
    const E_HUNT_NOT_ACTIVE: u64 = 3;
    const E_WRONG_SOLUTION: u64 = 4;
    const E_INSUFFICIENT_FUNDS: u64 = 5;

    public entry fun create_hunt(
        creator: &signer,
        clue_hash: vector<u8>,
        prize_amount: u64,
    ) acquires HuntStore {
        let creator_addr = signer::address_of(creator);
        
        if (!exists<HuntStore>(creator_addr)) {
            move_to(creator, HuntStore {
                hunts: simple_map::create(),
                next_hunt_id: 0,
                prize_pool: 0,
            });
        };

        let store = borrow_global_mut<HuntStore>(creator_addr);
        let hunt_id = store.next_hunt_id;
        
        // Transfer prize to the store's prize pool
        coin::transfer<AptosCoin>(creator, creator_addr, prize_amount);
        store.prize_pool = store.prize_pool + prize_amount;
        
        let hunt = Hunt {
            creator: creator_addr,
            clue_hash,
            prize_amount,
            is_active: true,
            winner: @0x0,
        };
        
        simple_map::add(&mut store.hunts, hunt_id, hunt);
        store.next_hunt_id = hunt_id + 1;
    }

    public entry fun submit_solution(
        solver: &signer,
        hunt_creator: &signer,
        hunt_id: u64,
        solution: vector<u8>,
    ) acquires HuntStore {
        let hunt_creator_addr = signer::address_of(hunt_creator);
        assert!(exists<HuntStore>(hunt_creator_addr), E_NOT_INITIALIZED);
        
        let store = borrow_global_mut<HuntStore>(hunt_creator_addr);
        assert!(simple_map::contains_key(&store.hunts, &hunt_id), E_HUNT_NOT_FOUND);
        
        let hunt = simple_map::borrow_mut(&mut store.hunts, &hunt_id);
        assert!(hunt.is_active, E_HUNT_NOT_ACTIVE);
        assert!(solution == hunt.clue_hash, E_WRONG_SOLUTION);
        
        hunt.is_active = false;
        hunt.winner = signer::address_of(solver);
        
        // Transfer prize from creator to solver
        coin::transfer<AptosCoin>(hunt_creator, signer::address_of(solver), hunt.prize_amount);
        store.prize_pool = store.prize_pool - hunt.prize_amount;
    }
}