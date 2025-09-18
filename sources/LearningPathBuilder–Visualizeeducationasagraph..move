module MyModule::LearningPathBuilder {
    use aptos_framework::signer;
    use std::vector;
    use std::string::{Self, String};

    /// Struct representing a learning path with connected courses
    struct LearningPath has store, key {
        path_name: String,
        courses: vector<String>,  // List of course names in the path
        creator: address,
        is_completed: bool,
    }

    /// Struct to track user progress on learning paths
    struct UserProgress has store, key {
        completed_courses: vector<String>,  // Courses completed by user
        active_paths: vector<String>,       // Active learning paths
    }

    /// Function to create a new learning path (acts as a node in the graph)
    public fun create_learning_path(
        creator: &signer, 
        path_name: String, 
        initial_courses: vector<String>
    ) {
        let creator_addr = signer::address_of(creator);
        
        let learning_path = LearningPath {
            path_name,
            courses: initial_courses,
            creator: creator_addr,
            is_completed: false,
        };
        
        // Initialize user progress if it doesn't exist
        if (!exists<UserProgress>(creator_addr)) {
            let user_progress = UserProgress {
                completed_courses: vector::empty<String>(),
                active_paths: vector::empty<String>(),
            };
            move_to(creator, user_progress);
        };
        
        move_to(creator, learning_path);
    }

    /// Function to enroll in a learning path and track progress
    public fun enroll_in_path(
        user: &signer, 
        path_creator: address, 
        course_to_complete: String
    ) acquires LearningPath, UserProgress {
        let user_addr = signer::address_of(user);
        let learning_path = borrow_global_mut<LearningPath>(path_creator);
        
        // Initialize user progress if it doesn't exist
        if (!exists<UserProgress>(user_addr)) {
            let user_progress = UserProgress {
                completed_courses: vector::empty<String>(),
                active_paths: vector::empty<String>(),
            };
            move_to(user, user_progress);
        };
        
        let user_progress = borrow_global_mut<UserProgress>(user_addr);
        
        // Add course to completed courses
        vector::push_back(&mut user_progress.completed_courses, course_to_complete);
        
        // Add path to active paths if not already present
        if (!vector::contains(&user_progress.active_paths, &learning_path.path_name)) {
            vector::push_back(&mut user_progress.active_paths, learning_path.path_name);
        };
    }
}