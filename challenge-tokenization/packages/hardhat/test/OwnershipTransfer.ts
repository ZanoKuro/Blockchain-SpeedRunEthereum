import { expect } from "chai";
import { network } from "hardhat";

describe("NFT handoff between two accounts", function () {
  it("moves ownership and enumeration while retaining the original metadata URI", async function () {
    const { ethers } = await network.create();
    const [alice, bob] = await ethers.getSigners();
    const nft = await ethers.deployContract("YourCollectible");
    await nft.waitForDeployment();
    const cid = "QmfVMAmNM1kDEBYrC2TPzQDoCRFH6F5tE1e9Mr4FkkR5Xr";
    await (await nft.mintItem(alice.address, cid)).wait();
    const id = await nft.tokenOfOwnerByIndex(alice.address, 0n);
    expect(await nft.ownerOf(id)).to.equal(alice.address);
    await expect(nft.transferFrom(alice.address, bob.address, id))
      .to.emit(nft, "Transfer").withArgs(alice.address, bob.address, id);
    expect(await nft.ownerOf(id)).to.equal(bob.address);
    expect(await nft.balanceOf(alice.address)).to.equal(0n);
    expect(await nft.tokenOfOwnerByIndex(bob.address, 0n)).to.equal(id);
    expect(await nft.tokenURI(id)).to.equal("https://ipfs.io/ipfs/" + cid);
  });
});
