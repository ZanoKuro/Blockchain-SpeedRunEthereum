"use client";

import { ContributeContractInteraction } from "./_components";
import type { NextPage } from "next";
import { getAddress, isAddress } from "viem";
import { useDeployedContractInfo } from "~~/hooks/scaffold-eth";

const CrowdFundPage: NextPage = () => {
  const { data: crowdFundContract } = useDeployedContractInfo({ contractName: "CrowdFund" });
  const address = crowdFundContract?.address;
  return <ContributeContractInteraction key={address} address={address && isAddress(address) ? (getAddress(address) as `0x${string}`) : undefined} />;
};

export default CrowdFundPage;
