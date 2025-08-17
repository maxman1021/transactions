import FungibleToken from "FungibleToken"
import FlowToken from "FlowToken"
import Bounty from "../contracts/Bounty.cdc"

transaction(
    hackerPostId: UInt64
) {
  let company: Address

  prepare(signer: auth(BorrowValue) & Account) {
    self.company = signer.address
  }

  execute {
    // Get the bounty contract reference first
    let bounty = getAccount(0x01).contracts.get(name: "Bounty")
    
    bounty.acceptBug(
      hackerPostId: self.hackerPostId,
      company: self.company
    )
  }
}
