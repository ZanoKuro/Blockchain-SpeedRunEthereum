import { getAddress, isAddress } from "viem";

export function checkedAddress(value: string): `0x${string}` {
  if (!isAddress(value)) throw new Error("Invalid oracle address");
  return getAddress(value) as `0x${string}`;
}
