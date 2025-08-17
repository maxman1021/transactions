import Test
import FungibleToken from 0xf233dcee88fe0abe
import FlowToken from 0x7e60df042a9c0868
import Bounty from 0x01

access(all) let account = Test.createAccount()
access(all) let companyAccount = Test.createAccount()
access(all) let hackerAccount = Test.createAccount()

access(all) fun testContract() {
    let err = Test.deployContract(
        name: "Bounty",
        path: "../contracts/Bounty.cdc",
        arguments: [],
    )

    Test.expect(err, Test.beNil())
}

access(all) fun testCompanyPost() {
    // Deploy the contract
    let err = Test.deployContract(
        name: "Bounty",
        path: "../contracts/Bounty.cdc",
        arguments: [],
    )
    Test.expect(err, Test.beNil())

    // Get the deployed contract
    let bounty = Test.getAccount(0x01).getContract(name: "Bounty") as! &Bounty.Bounty

    // Create a mock token vault for testing
    let mockTokenVault = Test.createEmptyVault<FlowToken.Vault>()
    
    // Test creating a company post
    let postId = bounty.createCompanyPost(
        policy: "Test bug bounty policy",
        tokenVault: mockTokenVault,
        company: companyAccount.address
    )

    // Verify the post was created
    Test.expect(postId, Test.equal(1))
    
    // Get the created post
    let companyPost = bounty.getCompanyPost(id: postId)
    Test.expect(companyPost, Test.not(Test.beNil()))
    
    if let CompanyPost = companyPost {
        Test.expect(CompanyPost.company, Test.equal(companyAccount.address))
        Test.expect(CompanyPost.policy, Test.equal("Test bug bounty policy"))
        Test.expect(CompanyPost.isActive, Test.equal(true))
    }
}

access(all) fun testHackerPost() {
    // Deploy the contract
    let err = Test.deployContract(
        name: "Bounty",
        path: "../contracts/Bounty.cdc",
        arguments: [],
    )
    Test.expect(err, Test.beNil())

    let bounty = Test.getAccount(0x01).getContract(name: "Bounty") as! &Bounty.Bounty

    // First create a company post
    let mockTokenVault = Test.createEmptyVault<FlowToken.Vault>()
    let companyPostId = bounty.createCompanyPost(
        policy: "Test policy",
        tokenVault: mockTokenVault,
        company: companyAccount.address
    )

    // Now create a hacker post
    let hackerPostId = bounty.createHackerPost(
        companyPostId: companyPostId,
        hacker: hackerAccount.address,
        tokenPreference: Type<@FlowToken.Vault>(),
        isAccepted: false,
        isPaid: false
    )

    // Verify the hacker post was created
    Test.expect(hackerPostId, Test.equal(1))
    
    let hackerPost = bounty.getHackerPost(id: hackerPostId)
    Test.expect(hackerPost, Test.not(Test.beNil()))
    
    if let Hackerpost = hackerPost {
        Test.expect(Hackerpost.hacker, Test.equal(hackerAccount.address))
        Test.expect(Hackerpost.companyPostId, Test.equal(companyPostId))
        Test.expect(Hackerpost.isAccepted, Test.equal(false))
        Test.expect(Hackerpost.isPaid, Test.equal(false))
    }
}

access(all) fun testPayBounty() {
    // Deploy the contract
    let err = Test.deployContract(
        name: "Bounty",
        path: "../contracts/Bounty.cdc",
        arguments: [],
    )
    Test.expect(err, Test.beNil())

    let bounty = Test.getAccount(0x01).getContract(name: "Bounty") as! &Bounty.Bounty

    // Create company post with some tokens
    let mockTokenVault = Test.createEmptyVault<FlowToken.Vault>()
    let companyPostId = bounty.createCompanyPost(
        policy: "Test policy",
        tokenVault: mockTokenVault,
        company: companyAccount.address
    )

    // Create hacker post
    let hackerPostId = bounty.createHackerPost(
        companyPostId: companyPostId,
        hacker: hackerAccount.address,
        tokenPreference: Type<@FlowToken.Vault>(),
        isAccepted: false,
        isPaid: false
    )

    // Accept the bug
    bounty.acceptBug(hackerPostId: hackerPostId, company: companyAccount.address)

    // Create a receiver for the hacker
    let hackerReceiver = Test.createAccount()
    let hackerVault = hackerReceiver.getAccount().getCapability<&{FungibleToken.Receiver}>(/public/flowTokenReceiver)

    // Pay the bounty
    let bountyAmount: UFix64 = 100.0
    bounty.payBounty(
        hackerPostId: hackerPostId,
        company: companyAccount.address,
        amountFlowToken: bountyAmount,
        payoutReceiver: hackerVault
    )

    // Verify the hacker post is marked as paid
    let hackerPost = bounty.getHackerPost(id: hackerPostId)
    Test.expect(hackerPost, Test.not(Test.beNil()))
    
    if let Hackerpost = hackerPost {
        Test.expect(Hackerpost.isPaid, Test.equal(true))
    }

    // Verify the post balance decreased
    let remainingBalance = bounty.postBalanceFlowToken(companyPostId: companyPostId)
    Test.expect(remainingBalance, Test.lessThan(100.0))
}

access(all) fun testIntegration() {
    // Deploy the contract
    let err = Test.deployContract(
        name: "Bounty",
        path: "../contracts/Bounty.cdc",
        arguments: [],
    )
    Test.expect(err, Test.beNil())

    let bounty = Test.getAccount(0x01).getContract(name: "Bounty") as! &Bounty.Bounty

    // Test the complete flow: Company post -> Hacker post -> Accept -> Pay
    let mockTokenVault = Test.createEmptyVault<FlowToken.Vault>()
    
    // 1. Company creates post
    let companyPostId = bounty.createCompanyPost(
        policy: "Integration test policy",
        tokenVault: mockTokenVault,
        company: companyAccount.address
    )
    Test.expect(companyPostId, Test.equal(1))

    // 2. Hacker submits bug report
    let hackerPostId = bounty.createHackerPost(
        companyPostId: companyPostId,
        hacker: hackerAccount.address,
        tokenPreference: Type<@FlowToken.Vault>(),
        isAccepted: false,
        isPaid: false
    )
    Test.expect(hackerPostId, Test.equal(1))

    // 3. Company accepts bug
    bounty.acceptBug(hackerPostId: hackerPostId, company: companyAccount.address)
    
    let hackerPost = bounty.getHackerPost(id: hackerPostId)
    if let Hackerpost = hackerPost {
        Test.expect(Hackerpost.isAccepted, Test.equal(true))
    }

    // 4. Pay bounty
    let hackerReceiver = Test.createAccount()
    let hackerVault = hackerReceiver.getAccount().getCapability<&{FungibleToken.Receiver}>(/public/flowTokenReceiver)
    
    bounty.payBounty(
        hackerPostId: hackerPostId,
        company: companyAccount.address,
        amountFlowToken: 50.0,
        payoutReceiver: hackerVault
    )

    // 5. Verify final state
    let finalHackerPost = bounty.getHackerPost(id: hackerPostId)
    if let Hackerpost = finalHackerPost {
        Test.expect(Hackerpost.isPaid, Test.equal(true))
    }
}
