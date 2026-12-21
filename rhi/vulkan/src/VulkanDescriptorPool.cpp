#include "quoll/core/Base.h"
#include "quoll/core/Debug.h"
#include "quoll/core/Engine.h"
#include "VulkanDescriptorPool.h"
#include "VulkanDescriptorSet.h"
#include "VulkanError.h"
#include "VulkanLog.h"

namespace quoll::rhi {

VulkanDescriptorPool::VulkanDescriptorPool(
    VulkanDeviceObject &device, VulkanResourceRegistry &registry,
    VulkanPipelineLayoutCache &pipelineLayoutCache)
    : mDevice(device), mRegistry(registry),
      mPipelineLayoutCache(pipelineLayoutCache) {
  createDescriptorPool();
}

VulkanDescriptorPool::~VulkanDescriptorPool() {
  if (mDescriptorPool) {
    vkDestroyDescriptorPool(mDevice, mDescriptorPool, nullptr);
    LOG_DEBUG_VK("Descriptor pool destroyed", mDescriptorPool);
  }
}

void VulkanDescriptorPool::createDescriptorPool() {
  static constexpr u32 NumUniformBuffers = 15000;
  static constexpr u32 NumUniformBuffersDynamic = 20;
  static constexpr u32 NumStorageBuffers = 10;
  static constexpr u32 NumSamplers = 1000;
  static constexpr u32 NumDescriptors = 30000;
  static constexpr u32 MaxTextureDescriptors = 8;

  static constexpr u32 MaxImageSamplers = MaxTextureDescriptors * NumSamplers;

  std::array<VkDescriptorPoolSize, 7> poolSizes{
      VkDescriptorPoolSize{VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER,
                           NumUniformBuffers},
      VkDescriptorPoolSize{VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER_DYNAMIC,
                           NumUniformBuffersDynamic},
      VkDescriptorPoolSize{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,
                           NumStorageBuffers},
      VkDescriptorPoolSize{VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER,
                           MaxImageSamplers},
      VkDescriptorPoolSize{VK_DESCRIPTOR_TYPE_SAMPLED_IMAGE,
                           MaxImageSamplers},
      VkDescriptorPoolSize{VK_DESCRIPTOR_TYPE_SAMPLER, MaxImageSamplers},
      VkDescriptorPoolSize{VK_DESCRIPTOR_TYPE_STORAGE_IMAGE,
                           MaxImageSamplers}};

  VkDescriptorPoolCreateInfo descriptorPoolInfo{};
  descriptorPoolInfo.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO;
  descriptorPoolInfo.pNext = nullptr;
  descriptorPoolInfo.flags = VK_DESCRIPTOR_POOL_CREATE_UPDATE_AFTER_BIND_BIT;
  descriptorPoolInfo.maxSets = NumDescriptors;
  descriptorPoolInfo.poolSizeCount = static_cast<u32>(poolSizes.size());
  descriptorPoolInfo.pPoolSizes = poolSizes.data();

  checkForVulkanError(vkCreateDescriptorPool(mDevice, &descriptorPoolInfo,
                                             nullptr, &mDescriptorPool),
                      "Failed to create descriptor pool");

  LOG_DEBUG_VK("Descriptor pool created. Samplers: "
                   << MaxImageSamplers << "; UB: " << NumUniformBuffers
                   << "; UBD: " << NumUniformBuffersDynamic
                   << "; SB: " << NumStorageBuffers
                   << "; Sampled images: " << MaxImageSamplers
                   << "; Storage images: " << MaxImageSamplers,
               mDescriptorPool);
}

Descriptor
VulkanDescriptorPool::createDescriptor(DescriptorLayoutHandle layout) {
  const auto &description =
      mPipelineLayoutCache.getDescriptorLayoutDescription(layout);
  VkDescriptorSetLayout vulkanLayout =
      mPipelineLayoutCache.getVulkanDescriptorSetLayout(layout);

  VkDescriptorSetAllocateInfo descriptorSetAllocateInfo{};
  descriptorSetAllocateInfo.sType =
      VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO;
  descriptorSetAllocateInfo.pNext = nullptr;
  descriptorSetAllocateInfo.descriptorPool = mDescriptorPool;
  descriptorSetAllocateInfo.pSetLayouts = &vulkanLayout;
  descriptorSetAllocateInfo.descriptorSetCount = 1;

  VkDescriptorSet descriptorSet = VK_NULL_HANDLE;
  checkForVulkanError(vkAllocateDescriptorSets(
                          mDevice, &descriptorSetAllocateInfo, &descriptorSet),
                      "Failed to allocate descriptor set",
                      description.debugName);

  mDevice.setObjectName(description.debugName, VK_OBJECT_TYPE_DESCRIPTOR_SET,
                        descriptorSet);

  mDescriptorSets.push_back(descriptorSet);

  QuollDebugOnly(
      { mDescriptorLayoutMap.insert_or_assign(descriptorSet, vulkanLayout); });

  auto handle = static_cast<DescriptorHandle>(mDescriptorSets.size());

  return Descriptor(new VulkanDescriptorSet(mDevice, mRegistry, descriptorSet),
                    handle);
}

void VulkanDescriptorPool::reset() {
  vkResetDescriptorPool(mDevice, mDescriptorPool, 0);
  mDescriptorSets.clear();
}

} // namespace quoll::rhi
