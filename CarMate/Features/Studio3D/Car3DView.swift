import SwiftUI
import SceneKit
import UIKit

/// 3D 车模展示占位实现：用 SceneKit 生成一辆极简“盒子车”，
/// 支持拖动旋转 / 双指缩放。后续把你自己的 USDZ / SCN 模型拖进来替换即可。
struct Car3DView: UIViewRepresentable {
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = Self.makeScene()
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    // MARK: - 占位场景

    static func makeScene() -> SCNScene {
        let scene = SCNScene()

        // 车身
        let body = SCNBox(width: 2.0, height: 0.6, length: 4.4, chamferRadius: 0.18)
        body.firstMaterial?.diffuse.contents = UIColor.systemIndigo
        body.firstMaterial?.metalness.contents = 0.6
        body.firstMaterial?.roughness.contents = 0.3
        let bodyNode = SCNNode(geometry: body)
        bodyNode.position = SCNVector3(0, 0.9, 0)
        scene.rootNode.addChildNode(bodyNode)

        // 座舱
        let cabin = SCNBox(width: 1.7, height: 0.55, length: 2.2, chamferRadius: 0.18)
        cabin.firstMaterial?.diffuse.contents = UIColor.systemTeal
        let cabinNode = SCNNode(geometry: cabin)
        cabinNode.position = SCNVector3(0, 1.4, -0.1)
        scene.rootNode.addChildNode(cabinNode)

        // 四个轮子
        let wheelGeometry = SCNCylinder(radius: 0.38, height: 0.28)
        wheelGeometry.firstMaterial?.diffuse.contents = UIColor.darkGray
        let xs: [Float] = [-1.02, 1.02]
        let zs: [Float] = [-1.45, 1.45]
        for x in xs {
            for z in zs {
                let wheel = SCNNode(geometry: wheelGeometry)
                wheel.eulerAngles = SCNVector3(0, 0, Float.pi / 2)
                wheel.position = SCNVector3(x, 0.38, z)
                scene.rootNode.addChildNode(wheel)
            }
        }

        // 地面
        let floor = SCNFloor()
        floor.reflectivity = 0.25
        floor.firstMaterial?.diffuse.contents = UIColor.systemGray5
        let floorNode = SCNNode(geometry: floor)
        scene.rootNode.addChildNode(floorNode)

        // 相机
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(5, 4, 7)
        cameraNode.look(at: SCNVector3(0, 0.8, 0))
        scene.rootNode.addChildNode(cameraNode)

        return scene
    }
}
