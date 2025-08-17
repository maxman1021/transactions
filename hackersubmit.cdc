import FungibleToken from "FungibleToken"
import FlowToken from "FlowToken"
import Bounty from "../contracts/Bounty.cdc"
import FUSD from "FUSD"

transaction(
    companyPostId: UInt64
) {
  let hacker: Address
  let tokenPreference: Type

  prepare(signer: auth(BorrowValue) & Account) {
    self.hacker = signer.address
    self.tokenPreference = FUSD.getType()
  }

  execute {

    Bounty.createHackerPost(
      companyPostId: companyPostId,
      hacker: self.hacker,
      tokenPreference: self.tokenPreference,
      isAccepted: false,
      isPaid: false
    )
  }
}
