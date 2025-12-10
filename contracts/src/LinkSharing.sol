// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract LinkSharing {
    uint256 public constant UPVOTE_COST = 0.0001 ether; // 10 cents in ETH (adjust based on ETH price)

    struct Post {
        uint256 id;
        address author;
        uint256 timestamp;
        uint256 upvotes;
        bool exists;
    }

    struct Comment {
        uint256 id;
        uint256 postId;
        address author;
        uint256 timestamp;
        uint256 upvotes;
        bool exists;
    }

    struct User {
        uint256 karma;
        uint256 postsSubmitted;
        uint256 commentsSubmitted;
    }

    mapping(uint256 => Post) public posts;
    mapping(uint256 => Comment) public comments;
    mapping(address => User) public users;
    mapping(uint256 => mapping(address => bool)) public postUpvotes; // postId => voter => hasVoted
    mapping(uint256 => mapping(address => bool)) public commentUpvotes; // commentId => voter => hasVoted

    uint256 public postCount;
    uint256 public commentCount;
    uint256 public totalPool;

    address public owner;

    event PostSubmitted(uint256 indexed postId, address indexed author, uint256 timestamp);
    event PostUpvoted(uint256 indexed postId, address indexed voter, uint256 newUpvoteCount);
    event CommentSubmitted(uint256 indexed commentId, uint256 indexed postId, address indexed author, uint256 timestamp);
    event CommentUpvoted(uint256 indexed commentId, address indexed voter, uint256 newUpvoteCount);
    event PoolWithdrawn(address indexed to, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function submitPost(uint256 postId) external {
        require(!posts[postId].exists, "Post already exists");

        posts[postId] = Post({
            id: postId,
            author: msg.sender,
            timestamp: block.timestamp,
            upvotes: 0,
            exists: true
        });

        users[msg.sender].postsSubmitted++;
        postCount++;

        emit PostSubmitted(postId, msg.sender, block.timestamp);
    }

    function upvotePost(uint256 postId) external payable {
        require(posts[postId].exists, "Post does not exist");
        require(msg.value == UPVOTE_COST, "Incorrect upvote amount");
        require(!postUpvotes[postId][msg.sender], "Already upvoted");

        postUpvotes[postId][msg.sender] = true;
        posts[postId].upvotes++;
        totalPool += msg.value;

        // Award karma to post author
        users[posts[postId].author].karma++;

        emit PostUpvoted(postId, msg.sender, posts[postId].upvotes);
    }

    function submitComment(uint256 commentId, uint256 postId) external {
        require(posts[postId].exists, "Post does not exist");
        require(!comments[commentId].exists, "Comment already exists");

        comments[commentId] = Comment({
            id: commentId,
            postId: postId,
            author: msg.sender,
            timestamp: block.timestamp,
            upvotes: 0,
            exists: true
        });

        users[msg.sender].commentsSubmitted++;
        commentCount++;

        emit CommentSubmitted(commentId, postId, msg.sender, block.timestamp);
    }

    function upvoteComment(uint256 commentId) external payable {
        require(comments[commentId].exists, "Comment does not exist");
        require(msg.value == UPVOTE_COST, "Incorrect upvote amount");
        require(!commentUpvotes[commentId][msg.sender], "Already upvoted");

        commentUpvotes[commentId][msg.sender] = true;
        comments[commentId].upvotes++;
        totalPool += msg.value;

        // Award karma to comment author
        users[comments[commentId].author].karma++;

        emit CommentUpvoted(commentId, msg.sender, comments[commentId].upvotes);
    }

    function getPost(uint256 postId) external view returns (Post memory) {
        require(posts[postId].exists, "Post does not exist");
        return posts[postId];
    }

    function getComment(uint256 commentId) external view returns (Comment memory) {
        require(comments[commentId].exists, "Comment does not exist");
        return comments[commentId];
    }

    function getUser(address userAddress) external view returns (User memory) {
        return users[userAddress];
    }

    function hasUpvotedPost(uint256 postId, address voter) external view returns (bool) {
        return postUpvotes[postId][voter];
    }

    function hasUpvotedComment(uint256 commentId, address voter) external view returns (bool) {
        return commentUpvotes[commentId][voter];
    }

    function withdrawPool(address payable to, uint256 amount) external onlyOwner {
        require(amount <= totalPool, "Insufficient pool balance");
        require(address(this).balance >= amount, "Insufficient contract balance");

        totalPool -= amount;
        to.transfer(amount);

        emit PoolWithdrawn(to, amount);
    }

    receive() external payable {
        totalPool += msg.value;
    }
}
