import FungibleToken from "FungibleToken"
import FlowToken from "FlowToken"
import Bounty from "Bounty"

transaction(hackerPostId: UInt64, company: Address, amountFlowToken: UFix64) {
  let connector: Bounty.SinkSwapConnector
  let hackerReceiver: &{FungibleToken.Receiver}

  prepare(hacker: auth(BorrowValue) & Account) {
    let flowVaultRef = hacker.storage.borrow<auth(FungibleToken.Withdraw) &FlowToken.Vault>(from: /storage/flowTokenVault)
      ?? panic("Missing FlowToken vault at /storage/flowTokenVault")
    self.hackerReceiver = flowVaultRef as &{FungibleToken.Receiver}

    self.connector = Bounty.SinkSwapConnector(routerAddress: company)
  }

  execute {
    Bounty.payBounty(
      hackerPostId: hackerPostId,
      company: company,
      amountFlowToken: amountFlowToken,
      sinkSwapConnector: self.connector,
      hackerTokenReceiver: self.hackerReceiver
    )
  }
}