# DoubleIt - Link Sharing with Paid Upvotes

## Project Summary

**What we've built:**

1. ✅ **Smart Contracts** - `/doubleit/main/contracts/`
   - `LinkSharing.sol` - Paid upvotes (0.0001 ETH), posts, comments, user profiles
   - Full test suite (16 tests passing)
   - Compiled ABI available

2. ✅ **Infrastructure**
   - Nix flake with Foundry, Bun, Node, Postgres
   - Monorepo with git worktrees
   - `.envrc` for direnv (only works in `/doubleit/main/`)

3. ✅ **Two Framework Branches** (in parallel worktrees)
   - `react-router` branch - React Router v7 + viem + Effect-ts
   - `tanstack-start` branch - TanStack Router + viem + Effect-ts (THIS BRANCH)

**Directory Structure:**
```
/home/miltu/doubleit/
├── main/              ← Main branch (contracts, nix config)
├── react-router/      ← React Router worktree
└── tanstack-start/    ← TanStack Start worktree (YOU ARE HERE)
```

**Current State:**
- Smart contracts are done and tested
- Both frontend frameworks initialized with dependencies installed
- **Next step:** Build minimal working demo (homepage, wallet, upvote) in BOTH frameworks to compare

**TODO:**
- [ ] Create contract config with ABI in both apps
- [ ] Build homepage with mock post list
- [ ] Add wallet connection (wagmi/viem)
- [ ] Implement upvote button (calls contract with 0.0001 ETH)
- [ ] Deploy contract to Base Sepolia testnet
- [ ] Compare DX between React Router vs TanStack

**Where to cd:**
- For contracts: `cd /home/miltu/doubleit/main` (has `.envrc` for forge)
- For React Router: `cd /home/miltu/doubleit/react-router/app`
- For TanStack: `cd /home/miltu/doubleit/tanstack-start/app`
