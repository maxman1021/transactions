import FungibleToken from "FungibleToken"
import FlowToken from "FlowToken"
import Bounty from "../contracts/Bounty.cdc"

transaction {
  let payment: @{FungibleToken.Vault}
  let company: Address

  prepare(signer: auth(BorrowValue) & Account) {
    let flowVaultRef = signer.storage.borrow<auth(FungibleToken.Withdraw) &FlowToken.Vault>(from: /storage/flowTokenVault)
      ?? panic("Missing FlowToken vault at /storage/flowTokenVault")

    self.payment <- flowVaultRef.withdraw(amount: 50.0) as @{FungibleToken.Vault}
    self.company = signer.address
  }

  execute {
    let connector = Bounty.SinkSwapConnector(routerAddress: self.company)

    Bounty.createCompanyPost(
      policy: "Test Policy",
      tokenVault: <- self.payment,
      company: self.company,
      sinkSwapConnector: self.sinkSwapConnector
    )
  }
}