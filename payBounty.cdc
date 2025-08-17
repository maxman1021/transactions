import FungibleToken from "FungibleToken"
import FlowToken from "FlowToken"
import Bounty from "../contracts/Bounty.cdc"

transaction(
    hackerPostId: UInt64,
    amountFlowToken: UFix64
) {
  let company: Address
  let sinkSwapConnector: Bounty.SinkSwapConnector

  prepare(signer: auth(BorrowValue) & Account) {
    self.company = signer.address
    self.sinkSwapConnector = Bounty.SinkSwapConnector(routerAddress: 0x2f8af5ed05bbde0d)
  }

  execute {

    let hackerAddress: Address = Bounty.hackerPosts[hackerPostId]!.hacker
    // Get the hacker's token receiver using the new Capability Controller API
    let hackerReceiver = getAccount(hackerAddress).capabilities.borrow<&{FungibleToken.Receiver}>(/public/flowTokenReceiver)!

    Bounty.payBounty(
      hackerPostId: hackerPostId,
      company: self.company,
      amountFlowToken: amountFlowToken,
      sinkSwapConnector: self.sinkSwapConnector,
      hackerTokenReceiver: hackerReceiver
    )
  }
}