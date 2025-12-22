// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.0.0
pragma solidity ^0.8.27;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721Enumerable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";



contract AModule2 is ERC721, ERC721Enumerable, Ownable {
    using Strings for uint256;
    uint256 private _nextTokenId = 1;
    string public baseURI;
    address public minter;

    constructor()
        ERC721("AModule2", "AM2")
        Ownable(msg.sender)
    {
        baseURI = "ipfs://QmWdxNrpNoHdMxuQusTo1nkpxkng3yGzjh3Qf4NfeF12hv/";
    }

        modifier onlyMinter() {
        require(msg.sender == minter, "Not authorized");
        _;
    }

        function setMinter(address _minter) external onlyOwner {
        minter = _minter;
    }

    function safeMint(address to) public onlyMinter returns (uint256) {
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
