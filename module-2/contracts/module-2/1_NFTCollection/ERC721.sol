// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.0.0
pragma solidity ^0.8.27;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721Enumerable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";


contract AModule2 is ERC721, ERC721Enumerable {
    using Strings for uint256;
    uint256 private _nextTokenId = 1;
    uint256 public mintLimit;
    string public baseURI;

    constructor(uint256 _limit)
        ERC721("AModule2", "AM2")
    {
        mintLimit = _limit;
        baseURI = "ipfs://QmWdxNrpNoHdMxuQusTo1nkpxkng3yGzjh3Qf4NfeF12hv/";
    }

    function safeMint(address to) public returns (uint256) {
        require(totalSupply() < mintLimit,"maximum mint limit reached");
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
        return tokenId;
    }

        function tokenURI(uint256 tokenId) public view override returns (string memory) {
        return string(abi.encodePacked(baseURI, tokenId.toString(), ".json"));
    }

    // The following functions are overrides required by Solidity.

    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override(ERC721, ERC721Enumerable) returns (address) {
        return super._update(to, tokenId, auth);
    }

    function _increaseBalance(address account, uint128 value)
        internal
        override(ERC721, ERC721Enumerable)
    {
        super._increaseBalance(account, value);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721Enumerable)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
