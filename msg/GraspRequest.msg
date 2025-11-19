# GraspRequest message - Input to trigger grasp generation

# std_msgs/Header header    # not sure if header is necessary
sensor_msgs/Image rgb_image
sensor_msgs/Image depth_image
sensor_msgs/CameraInfo depth_intrinsic
bool start_grasp_generation
