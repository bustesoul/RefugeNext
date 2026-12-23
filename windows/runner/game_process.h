#pragma once

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

void InspectGame(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
