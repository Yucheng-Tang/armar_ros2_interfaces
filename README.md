# Grasp Interfaces HKA

Custom ROS2 interface package for grasp generation using RGB-D input.

## Package Contents

### Messages

#### Action.msg
Defines a single grasp action with:
- `geometry_msgs/Pose grasp_pose` - 6D pose for the actual grasp (position + quaternion orientation)
- `geometry_msgs/Pose prepose` - 6D pose for pre-grasp approach position

#### GraspRequest.msg (Input Message)
Trigger message to request grasp generation:
- (`std_msgs/Header header`) - Timestamp and frame information
- `sensor_msgs/Image rgb_image` - RGB image input
- `sensor_msgs/Image depth_image` - Depth image input
- `sensor_msgs/CameraInfo depth_intrinsic` - Camera calibration parameters
- `bool start_grasp_generation` - Trigger flag to start generation

#### GraspTrigger.msg (Input Message)
Simple trigger message with only one boolean:
- `bool start_grasp_generation` - Trigger flag to start generation

#### GraspResponse.msg (Output Message)
Response message containing generated grasps:
- (`std_msgs/Header header`) - Timestamp and frame information
- `string robot_id` - Robot identifier (e.g., "Franka Research 3")
- `armar_ros2_interfaces/Action[] actions` - List of possible grasp actions

### Services

#### GraspGeneration.srv (Optional)
Service interface combining request and response messages above.

## Usage Examples

### Publish/Subscribe Pattern (Using Messages)

#### Python Publisher/Subscriber Example

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image, CameraInfo
from armar_ros2_interfaces.msg import GraspRequest, GraspResponse

class GraspRequestPublisher(Node):
    def __init__(self):
        super().__init__('grasp_request_publisher')
        self.publisher = self.create_publisher(
            GraspRequest, 
            'grasp_request', 
            10
        )
        
    def publish_request(self, rgb_img, depth_img, camera_info):
        msg = GraspRequest()
        msg.header.stamp = self.get_clock().now().to_msg()
        msg.header.frame_id = 'camera_link'
        msg.rgb_image = rgb_img
        msg.depth_image = depth_img
        msg.depth_intrinsic = camera_info
        msg.start_grasp_generation = True
        
        self.publisher.publish(msg)
        self.get_logger().info('Published grasp request')


class GraspResponseSubscriber(Node):
    def __init__(self):
        super().__init__('grasp_response_subscriber')
        self.subscription = self.create_subscription(
            GraspResponse,
            'grasp_response',
            self.response_callback,
            10
        )
        
    def response_callback(self, msg):
        self.get_logger().info(f'Received response for robot: {msg.robot_id}')
        self.get_logger().info(f'Number of grasps: {len(msg.actions)}')
        
        for idx, action in enumerate(msg.actions):
            self.get_logger().info(f'Grasp {idx}:')
            self.get_logger().info(f'  Position: [{action.grasp_pose.position.x}, '
                                 f'{action.grasp_pose.position.y}, '
                                 f'{action.grasp_pose.position.z}]')


class GraspGenerator(Node):
    """Example node that processes requests and publishes responses"""
    def __init__(self):
        super().__init__('grasp_generator')
        
        # Subscribe to requests
        self.subscription = self.create_subscription(
            GraspRequest,
            'grasp_request',
            self.request_callback,
            10
        )
        
        # Publish responses
        self.publisher = self.create_publisher(
            GraspResponse,
            'grasp_response',
            10
        )
        
    def request_callback(self, request_msg):
        if not request_msg.start_grasp_generation:
            return
            
        self.get_logger().info('Processing grasp generation request...')
        
        # TODO: Implement your grasp generation algorithm here
        # This is where you would process the RGB-D images
        
        # Create response
        response = GraspResponse()
        response.header.stamp = self.get_clock().now().to_msg()
        response.header.frame_id = request_msg.header.frame_id
        response.robot_id = "Franka Research 3"
        
        # TODO: Add your generated actions to response.actions
        # Example:
        # from geometry_msgs.msg import Pose, Point, Quaternion
        # from armar_ros2_interfaces.msg import Action
        # 
        # action = Action()
        # action.grasp_pose.position = Point(x=0.5, y=0.0, z=0.2)
        # action.grasp_pose.orientation = Quaternion(x=0.0, y=0.0, z=0.0, w=1.0)
        # action.prepose.position = Point(x=0.5, y=0.0, z=0.3)
        # action.prepose.orientation = Quaternion(x=0.0, y=0.0, z=0.0, w=1.0)
        # response.actions.append(action)
        
        self.publisher.publish(response)
        self.get_logger().info('Published grasp response')


def main():
    rclpy.init()
    
    # Example: Create generator node
    generator = GraspGenerator()
    
    try:
        rclpy.spin(generator)
    except KeyboardInterrupt:
        pass
    finally:
        generator.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
```

#### C++ Publisher/Subscriber Example

```cpp
#include <rclcpp/rclcpp.hpp>
#include <armar_ros2_interfaces/msg/grasp_request.hpp>
#include <armar_ros2_interfaces/msg/grasp_response.hpp>
#include <sensor_msgs/msg/image.hpp>
#include <sensor_msgs/msg/camera_info.hpp>

class GraspRequestPublisher : public rclcpp::Node
{
public:
    GraspRequestPublisher() : Node("grasp_request_publisher")
    {
        publisher_ = this->create_publisher(
            "grasp_request", 10);
    }
    
    void publish_request(
        const sensor_msgs::msg::Image& rgb,
        const sensor_msgs::msg::Image& depth,
        const sensor_msgs::msg::CameraInfo& intrinsic)
    {
        auto msg = armar_ros2_interfaces::msg::GraspRequest();
        msg.header.stamp = this->now();
        msg.header.frame_id = "camera_link";
        msg.rgb_image = rgb;
        msg.depth_image = depth;
        msg.depth_intrinsic = intrinsic;
        msg.start_grasp_generation = true;
        
        publisher_->publish(msg);
        RCLCPP_INFO(this->get_logger(), "Published grasp request");
    }

private:
    rclcpp::Publisher::SharedPtr publisher_;
};

class GraspResponseSubscriber : public rclcpp::Node
{
public:
    GraspResponseSubscriber() : Node("grasp_response_subscriber")
    {
        subscription_ = this->create_subscription(
            "grasp_response", 10,
            std::bind(&GraspResponseSubscriber::response_callback, this, std::placeholders::_1));
    }

private:
    void response_callback(const armar_ros2_interfaces::msg::GraspResponse::SharedPtr msg)
    {
        RCLCPP_INFO(this->get_logger(), "Received response for robot: %s", 
                    msg->robot_id.c_str());
        RCLCPP_INFO(this->get_logger(), "Number of grasps: %zu", msg->actions.size());
        
        for (size_t i = 0; i < msg->actions.size(); i++) {
            const auto& action = msg->actions[i];
            RCLCPP_INFO(this->get_logger(), "Grasp %zu position: [%.3f, %.3f, %.3f]",
                       i, action.grasp_pose.position.x,
                       action.grasp_pose.position.y,
                       action.grasp_pose.position.z);
        }
    }
    
    rclcpp::Subscription::SharedPtr subscription_;
};

class GraspGenerator : public rclcpp::Node
{
public:
    GraspGenerator() : Node("grasp_generator")
    {
        subscription_ = this->create_subscription(
            "grasp_request", 10,
            std::bind(&GraspGenerator::request_callback, this, std::placeholders::_1));
            
        publisher_ = this->create_publisher(
            "grasp_response", 10);
    }

private:
    void request_callback(const armar_ros2_interfaces::msg::GraspRequest::SharedPtr request)
    {
        if (!request->start_grasp_generation) {
            return;
        }
        
        RCLCPP_INFO(this->get_logger(), "Processing grasp generation request...");
        
        // TODO: Implement your grasp generation algorithm here
        
        auto response = armar_ros2_interfaces::msg::GraspResponse();
        response.header.stamp = this->now();
        response.header.frame_id = request->header.frame_id;
        response.robot_id = "Franka Research 3";
        
        // TODO: Add your generated actions to response.actions
        
        publisher_->publish(response);
        RCLCPP_INFO(this->get_logger(), "Published grasp response");
    }
    
    rclcpp::Subscription::SharedPtr subscription_;
    rclcpp::Publisher::SharedPtr publisher_;
};

int main(int argc, char** argv)
{
    rclcpp::init(argc, argv);
    rclcpp::spin(std::make_shared());
    rclcpp::shutdown();
    return 0;
}
```

### Service Pattern (Using .srv file)

#### Python Service Example

```python
import rclpy
from rclpy.node import Node
from armar_ros2_interfaces.srv import GraspGeneration

class GraspService(Node):
    def __init__(self):
        super().__init__('grasp_service')
        self.srv = self.create_service(
            GraspGeneration, 
            'grasp_generation',
            self.generate_grasps_callback
        )
        
    def generate_grasps_callback(self, request, response):
        self.get_logger().info('Generating grasps...')
        
        # TODO: Process RGB-D images and generate grasps
        
        response.robot_id = "Franka Research 3"
        # TODO: Populate response.actions with generated grasps
        
        return response


class GraspClient(Node):
    def __init__(self):
        super().__init__('grasp_client')
        self.client = self.create_client(GraspGeneration, 'grasp_generation')
        
        while not self.client.wait_for_service(timeout_sec=1.0):
            self.get_logger().info('Waiting for service...')
    
    def send_request(self, rgb_img, depth_img, camera_info):
        request = GraspGeneration.Request()
        request.rgb_image = rgb_img
        request.depth_image = depth_img
        request.depth_intrinsic = camera_info
        request.start_grasp_generation = True
        
        future = self.client.call_async(request)
        return future
```

## Message Format Details

### 6D Pose (geometry_msgs/Pose)
Each pose consists of:
- `Point position` (x, y, z in meters)
- `Quaternion orientation` (x, y, z, w)

### Robot ID
The `robot_id` field should contain the robot identifier string, for example: `"Franka Research 3"`

## Topic Names (Recommended)
- Input: `/grasp_request` (GraspRequest messages)
- Output: `/grasp_response` (GraspResponse messages)

Or for services:
- Service: `/grasp_generation` (GraspGeneration service)

## License

MIT
