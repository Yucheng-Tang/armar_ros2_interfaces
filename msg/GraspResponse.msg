# GraspResponse message - Output containing generated grasps

# std_msgs/Header header     # not sure if header is necessary
string robot_id                              # Robot identifier (e.g., "Franka Research 3")
grasp_interfaces_hka/Action[] actions            # List of possible grasp actions
