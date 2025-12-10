// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {LinkSharing} from "../src/LinkSharing.sol";

contract LinkSharingTest is Test {
    LinkSharing public linkSharing;
    address public owner;
    address public user1;
    address public user2;

    uint256 constant UPVOTE_COST = 0.0001 ether;

    function setUp() public {
        owner = address(this);
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");

        linkSharing = new LinkSharing();

        // Fund test users
        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
    }

    function test_SubmitPost() public {
        uint256 postId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        LinkSharing.Post memory post = linkSharing.getPost(postId);
        assertEq(post.id, postId);
        assertEq(post.author, user1);
        assertEq(post.upvotes, 0);
        assertTrue(post.exists);

        assertEq(linkSharing.postCount(), 1);

        LinkSharing.User memory user = linkSharing.getUser(user1);
        assertEq(user.postsSubmitted, 1);
    }

    function test_RevertWhen_SubmitDuplicatePost() public {
        uint256 postId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        vm.expectRevert("Post already exists");
        linkSharing.submitPost(postId);
    }

    function test_UpvotePost() public {
        uint256 postId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        linkSharing.upvotePost{value: UPVOTE_COST}(postId);

        LinkSharing.Post memory post = linkSharing.getPost(postId);
        assertEq(post.upvotes, 1);

        assertTrue(linkSharing.hasUpvotedPost(postId, user2));

        LinkSharing.User memory author = linkSharing.getUser(user1);
        assertEq(author.karma, 1);

        assertEq(linkSharing.totalPool(), UPVOTE_COST);
    }

    function test_RevertWhen_UpvotePostWithIncorrectAmount() public {
        uint256 postId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        vm.expectRevert("Incorrect upvote amount");
        linkSharing.upvotePost{value: 0.01 ether}(postId);
    }

    function test_RevertWhen_UpvotePostTwice() public {
        uint256 postId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        linkSharing.upvotePost{value: UPVOTE_COST}(postId);

        vm.prank(user2);
        vm.expectRevert("Already upvoted");
        linkSharing.upvotePost{value: UPVOTE_COST}(postId);
    }

    function test_RevertWhen_UpvoteNonExistentPost() public {
        vm.prank(user1);
        vm.expectRevert("Post does not exist");
        linkSharing.upvotePost{value: UPVOTE_COST}(999);
    }

    function test_SubmitComment() public {
        uint256 postId = 1;
        uint256 commentId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        linkSharing.submitComment(commentId, postId);

        LinkSharing.Comment memory comment = linkSharing.getComment(commentId);
        assertEq(comment.id, commentId);
        assertEq(comment.postId, postId);
        assertEq(comment.author, user2);
        assertEq(comment.upvotes, 0);
        assertTrue(comment.exists);

        assertEq(linkSharing.commentCount(), 1);

        LinkSharing.User memory user = linkSharing.getUser(user2);
        assertEq(user.commentsSubmitted, 1);
    }

    function test_RevertWhen_SubmitCommentOnNonExistentPost() public {
        uint256 commentId = 1;

        vm.prank(user1);
        vm.expectRevert("Post does not exist");
        linkSharing.submitComment(commentId, 999);
    }

    function test_UpvoteComment() public {
        uint256 postId = 1;
        uint256 commentId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        linkSharing.submitComment(commentId, postId);

        vm.prank(user1);
        linkSharing.upvoteComment{value: UPVOTE_COST}(commentId);

        LinkSharing.Comment memory comment = linkSharing.getComment(commentId);
        assertEq(comment.upvotes, 1);

        assertTrue(linkSharing.hasUpvotedComment(commentId, user1));

        LinkSharing.User memory author = linkSharing.getUser(user2);
        assertEq(author.karma, 1);

        assertEq(linkSharing.totalPool(), UPVOTE_COST);
    }

    function test_RevertWhen_UpvoteCommentTwice() public {
        uint256 postId = 1;
        uint256 commentId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        linkSharing.submitComment(commentId, postId);

        vm.prank(user1);
        linkSharing.upvoteComment{value: UPVOTE_COST}(commentId);

        vm.prank(user1);
        vm.expectRevert("Already upvoted");
        linkSharing.upvoteComment{value: UPVOTE_COST}(commentId);
    }

    function test_MultipleUpvotesAccumulatePool() public {
        uint256 postId1 = 1;
        uint256 postId2 = 2;

        vm.prank(user1);
        linkSharing.submitPost(postId1);

        vm.prank(user2);
        linkSharing.submitPost(postId2);

        vm.prank(user1);
        linkSharing.upvotePost{value: UPVOTE_COST}(postId2);

        vm.prank(user2);
        linkSharing.upvotePost{value: UPVOTE_COST}(postId1);

        assertEq(linkSharing.totalPool(), UPVOTE_COST * 2);
    }

    function test_WithdrawPool() public {
        uint256 postId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        linkSharing.upvotePost{value: UPVOTE_COST}(postId);

        uint256 initialBalance = user1.balance;

        linkSharing.withdrawPool(payable(user1), UPVOTE_COST);

        assertEq(user1.balance, initialBalance + UPVOTE_COST);
        assertEq(linkSharing.totalPool(), 0);
    }

    function test_RevertWhen_WithdrawPoolAsNonOwner() public {
        uint256 postId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user2);
        linkSharing.upvotePost{value: UPVOTE_COST}(postId);

        vm.prank(user1);
        vm.expectRevert("Not owner");
        linkSharing.withdrawPool(payable(user1), UPVOTE_COST);
    }

    function test_RevertWhen_WithdrawMoreThanPool() public {
        vm.expectRevert("Insufficient pool balance");
        linkSharing.withdrawPool(payable(owner), 1 ether);
    }

    function test_ReceiveDirectPayment() public {
        vm.prank(user1);
        (bool success,) = address(linkSharing).call{value: 1 ether}("");
        assertTrue(success);

        assertEq(linkSharing.totalPool(), 1 ether);
    }

    function test_UserKarmaAccumulation() public {
        uint256 postId = 1;
        uint256 commentId = 1;

        vm.prank(user1);
        linkSharing.submitPost(postId);

        vm.prank(user1);
        linkSharing.submitComment(commentId, postId);

        vm.prank(user2);
        linkSharing.upvotePost{value: UPVOTE_COST}(postId);

        vm.prank(user2);
        linkSharing.upvoteComment{value: UPVOTE_COST}(commentId);

        LinkSharing.User memory user = linkSharing.getUser(user1);
        assertEq(user.karma, 2); // 1 from post upvote, 1 from comment upvote
        assertEq(user.postsSubmitted, 1);
        assertEq(user.commentsSubmitted, 1);
    }
}
