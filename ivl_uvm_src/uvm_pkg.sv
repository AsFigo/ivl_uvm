// ========== Copyright Header Begin ==========================
// 
// Project: IVL_UVM
// File: uvm_pkg.sv
// Author(s): Srinivasan Venkataramanan
//            Ajeetha Kumari Venkatesan
//
// Copyright (c) VerifWorks 2016-2020  All Rights Reserved.
// Contact us via: support@verifworks.com
// Copyright (c) 2026 AsFigo (https://www.asfigo.com)
// DO NOT ALTER OR REMOVE COPYRIGHT NOTICES.
// 
// SPDX-License-Identifier: Apache-2.0
//
// Licensed under the Apache License, Version 2.0 (the
// "License"); you may not use this file except in
// compliance with the License.  You may obtain a copy of
// the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in
// writing, software distributed under the License is
// distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR
// CONDITIONS OF ANY KIND, either express or implied.  See
// the License for the specific language governing
// permissions and limitations under the License.
// ========== Copyright Header End ============================
////////////////////////////////////////////////////////////////////////
// Use this file instead of ivl_uvm_pkg.sv when the code to compile is written
// for the BCL: it expects the package to be called uvm_pkg
// (import uvm_pkg::*) and the macros to come from uvm_macros.svh.
// List it where ivl_uvm_pkg.sv would be listed (one of the two, not both).
`define IVL_UVM_PKG_NAME uvm_pkg
`include "ivl_uvm_pkg.sv"
