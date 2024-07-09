// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "remix_tests.sol";
import "remix_accounts.sol";
import "./contract.sol";
import "./MockERC20.sol"; // Importa tu contrato de prueba ERC20

contract ContractBuyCardTest {
    ContractBuyCard contractBuyCard;
    address owner;
    address buyer;
    address seller;
    address usdtAddress;
    address usdcAddress;
    MockERC20 usdtToken; // Usa el contrato de prueba ERC20
    MockERC20 usdcToken; // Usa el contrato de prueba ERC20

    function beforeAll() public {
        owner = address(this); // Usa la cuenta de prueba Remix como el owner
        buyer = TestsAccounts.getAccount(1); // Usa la cuenta de prueba Remix como el buyer
        seller = TestsAccounts.getAccount(2); // Usa la cuenta de prueba Remix como el seller

        // Deploy the contract with mock ERC20 tokens
        usdtToken = new MockERC20();
        usdcToken = new MockERC20();
        usdtAddress = address(usdtToken);
        usdcAddress = address(usdcToken);
        contractBuyCard = new ContractBuyCard(owner, usdtAddress, usdcAddress, seller);
    }

    function beforeEach() public {
        // Reset contract state before each test
        // (Optional: You can add resetting logic here if needed)
        uint256 balance1 = usdtToken.balanceOf(address(seller));
        usdtToken.burn(seller , balance1);

        uint256 balance11 = usdcToken.balanceOf(address(seller));
        usdcToken.burn(seller , balance11);

        uint256 balance12 = usdtToken.balanceOf(address(buyer));
        usdtToken.burn(buyer , balance12);

        uint256 balance112 = usdcToken.balanceOf(address(buyer));
        usdcToken.burn(buyer , balance112);
    }


    function testRechargeUSDC() public {
        uint256 amount = 50;

        // Approve tokens to contractBuyCard from the buyer
        usdcToken.approve(address(contractBuyCard), amount);

        // Perform the recharge
        contractBuyCard.rechargeUSDC(amount);

        // Assert contract balance
        uint256 sellerBalance = usdcToken.balanceOf(address(seller));
        Assert.equal(sellerBalance, amount, "Seller balance should match recharge amount");
    }

    function testRechargeUSDT() public {
        uint256 amount = 50;

        // Approve tokens to contractBuyCard from the buyer
        usdtToken.approve(address(contractBuyCard), amount);

        // Perform the recharge
        contractBuyCard.rechargeUSDT(amount);

        // Assert contract balance
        uint256 sellerBalance = usdtToken.balanceOf(address(seller));
        Assert.equal(sellerBalance, amount, "Seller balance should match recharge amount");
    }

    function testBuyUSDT() public {
        uint256 amount = 50;
        string memory _transactionId = "123";
        string memory _keyPass = "key";

        // Approve tokens to contractBuyCard from the buyer
        usdtToken.approve(address(contractBuyCard), amount);

        // Perform the buy
        contractBuyCard.buyUSDT(amount, _transactionId, _keyPass);

        // Assert contract balance
        uint256 contractBalance = usdtToken.balanceOf(address(contractBuyCard));
        Assert.equal(contractBalance, amount, "Contract balance should match recharge amount");
   
    }

    function testBuyUSDC() public {
        uint256 amount = 50;
        string memory _transactionId = "1234";
        string memory _keyPass = "key";

        // Approve tokens to contractBuyCard from the buyer
        usdcToken.approve(address(contractBuyCard), amount);

        // Perform the buy
        contractBuyCard.buyUSDC(amount, _transactionId, _keyPass);

        // Assert contract balance
        uint256 contractBalance = usdcToken.balanceOf(address(contractBuyCard));
        Assert.equal(contractBalance, amount, "Contract balance should match recharge amount");
   
    }

    function testConfirmation() public {
        uint256 amount = 50;
        string memory _transactionId = "123";
        string memory _keyPass = "key";

        // Perform the buy
        contractBuyCard.confirmation(_transactionId, _keyPass);

        // Llama a la función desde el contexto de 'owner'
        (address user, uint256 amountPurchased, string memory key, address contractAddress,) = contractBuyCard.getTransactionDetails(_transactionId);

        Assert.equal(user, owner, "Usuario incorrecto");
        Assert.equal(amountPurchased, amount, "Cantidad incorrecta");
        Assert.equal(contractAddress, usdtAddress, "Direccion del contrato incorrecta");
        Assert.equal(key, _keyPass, "key incorrecta");

        // Assert contract balance
        uint256 sellerBalance = usdtToken.balanceOf(address(seller));
        Assert.equal(sellerBalance, amount, "Seller balance should match recharge amount");
   
    }

    function testRefund() public {
        uint256 amount = 50;
        string memory _transactionId = "1234";
        string memory _keyPass = "key";

        // Perform the buy
        contractBuyCard.refund(_transactionId, _keyPass);

        // Llama a la función desde el contexto de 'owner'
        (address user, uint256 amountPurchased, string memory key, address contractAddress,) = contractBuyCard.getTransactionDetails(_transactionId);

        Assert.equal(user, owner, "Usuario incorrecto");
        Assert.equal(amountPurchased, amount, "Cantidad incorrecta");
        Assert.equal(contractAddress, usdcAddress, "Direccion del contrato incorrecta");
        Assert.equal(key, _keyPass, "key incorrecta");
   
    }

    function testUpdateSeller() public  {
        contractBuyCard.updateSeller(buyer);

        address newseller = contractBuyCard.getSeller();

        Assert.equal(buyer, newseller, "Usuario incorrecto");
    }


}
