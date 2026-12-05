0764C0  push   ebp
0764C1  mov    ebp, esp
0764C3  sub    esp, 0x50
0764C6  push   edi
0764C7  push   esi
0764C8  push   ebx
0764C9  lea    edi, [0xbee88]
0764CF  sub    esp, 0x10
0764D2  cmp    byte ptr [0xb0002], 0
0764D9  je     0x764e2
0764DB  mov    byte ptr [0xb0002], 0
0764E2  mov    ebx, dword ptr [ebp + 8]
0764E5  mov    dword ptr [esp], ebx
0764E8  call   0x759b8
0764ED  mov    dword ptr [ebp - 4], eax
0764F0  mov    dword ptr [esp], ebx
0764F3  call   0x75e7c
0764F8  mov    esi, eax
0764FA  mov    dword ptr [esp], ebx
0764FD  call   0x759e8
076502  mov    dword ptr [ebp - 0xc], eax
076505  mov    dword ptr [esp], ebx
076508  call   0x7621c
07650D  mov    dword ptr [ebp - 8], eax
076510  test   byte ptr [ebx + 0x104], 4
076517  je     0x76523
076519  sub    eax, eax
07651B  mov    dword ptr [esi + 8], eax
07651E  mov    dword ptr [esi + 4], eax
076521  mov    dword ptr [esi], eax
076523  mov    dword ptr [esp], ebx
076526  mov    eax, dword ptr [ebx + 0x28]
076529  call   dword ptr [eax + 0x14]
07652C  mov    dword ptr [ebp - 0x10], eax
07652F  mov    eax, dword ptr [ebp - 4]
076532  mov    ecx, dword ptr [eax]
076534  mov    dword ptr [0xbee88], ecx
07653A  mov    edx, dword ptr [eax + 4]
07653D  mov    dword ptr [0xbee8c], edx
076543  mov    eax, dword ptr [eax + 8]
076546  mov    dword ptr [0xbee90], eax
07654B  add    ecx, dword ptr [esi]
07654D  mov    dword ptr [0xbee88], ecx
076553  add    edx, dword ptr [esi + 4]
076556  mov    dword ptr [0xbee8c], edx
07655C  add    eax, dword ptr [esi + 8]
07655F  mov    esi, dword ptr [ebp - 8]
076562  mov    dword ptr [0xbee90], eax
076567  add    ecx, dword ptr [esi]
076569  mov    dword ptr [0xbee88], ecx
07656F  add    edx, dword ptr [esi + 4]
076572  mov    dword ptr [0xbee8c], edx
076578  mov    edx, dword ptr [ebp - 8]
07657B  add    eax, dword ptr [edx + 8]
07657E  mov    dword ptr [0xbee90], eax
076583  mov    dword ptr [esp], ecx
076586  mov    eax, dword ptr [ebp - 0x10]
076589  mov    dword ptr [esp + 4], eax
07658D  call   0x15d98
076592  mov    dword ptr [0xbee88], eax
076597  mov    eax, dword ptr [edi + 4]
07659A  mov    dword ptr [esp], eax
07659D  mov    eax, dword ptr [ebp - 0x10]
0765A0  mov    dword ptr [esp + 4], eax
0765A4  call   0x15d98
0765A9  mov    dword ptr [edi + 4], eax
0765AC  mov    eax, dword ptr [edi + 8]
0765AF  mov    dword ptr [esp], eax
0765B2  mov    eax, dword ptr [ebp - 0x10]
0765B5  mov    dword ptr [esp + 4], eax
0765B9  call   0x15d98
0765BE  mov    dword ptr [edi + 8], eax
0765C1  mov    eax, dword ptr [0xbee90]
0765C6  neg    eax
0765C8  mov    dword ptr [ebx + 0x114], eax
0765CE  mov    eax, dword ptr [ebx + 0x114]
0765D4  mov    dword ptr [esp], eax
0765D7  mov    eax, dword ptr [0xaff50]
0765DC  mov    dword ptr [esp + 4], eax
0765E0  call   0x15d98
0765E5  mov    dword ptr [ebx + 0x114], eax
0765EB  mov    ecx, dword ptr [ebx]
0765ED  cmp    ecx, dword ptr [0xbd9c0]
0765F3  jne    0x766fe
0765F9  xor    eax, eax
0765FB  mov    al, byte ptr [ebx + 0xa6]
076601  sar    eax, 1
076603  shl    eax, 8
076606  mov    dword ptr [ebp - 0x14], eax
076609  mov    eax, dword ptr [0xafff4]
07660E  sub    eax, dword ptr [0xaeae0]
076614  mov    dword ptr [0xafff4], eax
076619  mov    eax, dword ptr [ebx + 0x114]
07661F  mov    dword ptr [ebp - 0x20], eax
076622  mov    eax, dword ptr [ebp - 0x20]
076625  test   eax, eax
076627  jge    0x7662e
076629  neg    eax
07662B  mov    dword ptr [ebp - 0x20], eax
07662E  mov    dword ptr [ebp - 0x1c], eax
076631  mov    eax, dword ptr [0xafff8]
076636  cmp    dword ptr [ebp - 0x1c], eax
076639  setge  al
07663C  shl    eax, 0x18
07663F  sar    eax, 0x18
076642  test   al, al
076644  je     0x766de
07664A  mov    eax, dword ptr [ebx + 0x114]
076650  mov    dword ptr [ebp - 0x20], eax
076653  mov    eax, dword ptr [ebp - 0x20]
076656  test   eax, eax
076658  jge    0x7665f
07665A  neg    eax
07665C  mov    dword ptr [ebp - 0x20], eax
07665F  mov    dword ptr [ebp - 0x18], eax
076662  mov    eax, dword ptr [ebp - 0x14]
076665  cmp    dword ptr [ebp - 0x18], eax
076668  setge  al
07666B  shl    eax, 0x18
07666E  sar    eax, 0x18
076671  test   al, al
076673  je     0x766de
076675  cmp    dword ptr [0xafff4], 0
07667C  jg     0x766de
07667E  mov    eax, dword ptr [ecx + 0x18]
076681  lea    esi, [ebp - 0x3c]
076684  mov    dword ptr [ebp - 0x3c], eax
076687  mov    eax, dword ptr [ecx + 0x1c]
07668A  mov    dword ptr [ebp - 0x38], eax
07668D  mov    eax, dword ptr [ecx + 0x20]
076690  mov    dword ptr [ebp - 0x34], eax
076693  mov    ecx, dword ptr [ebx]
076695  lea    eax, [ebp - 0x2c]
076698  mov    dword ptr [esp], eax
07669B  mov    dword ptr [esp + 4], ecx
07669F  mov    eax, dword ptr [ecx + 0xc]
0766A2  call   dword ptr [eax + 0x4c]
0766A5  lea    eax, [ebp - 0x4c]
0766A8  mov    edx, dword ptr [ebp - 0x2c]
0766AB  mov    dword ptr [ebp - 0x4c], edx
0766AE  mov    edx, dword ptr [ebp - 0x28]
0766B1  mov    dword ptr [ebp - 0x48], edx
0766B4  mov    edx, dword ptr [ebp - 0x24]
0766B7  mov    dword ptr [ebp - 0x44], edx
0766BA  mov    dword ptr [esp], 0xc
0766C1  mov    dword ptr [esp + 4], esi
0766C5  mov    dword ptr [esp + 8], eax
0766C9  mov    eax, dword ptr [ebx]
0766CB  mov    dword ptr [esp + 0xc], eax
0766CF  call   0x675e0
0766D4  mov    dword ptr [0xafff4], 0x300
0766DE  mov    eax, dword ptr [ebx + 0x114]
0766E4  mov    dword ptr [ebp - 0x24], eax
0766E7  mov    eax, dword ptr [ebp - 0x24]
0766EA  test   eax, eax
0766EC  jge    0x766f0
0766EE  neg    eax
0766F0  lea    ecx, [0xafff8]
0766F6  mov    dword ptr [ebp - 0x20], eax
0766F9  mov    eax, dword ptr [ebp - 0x20]
0766FC  mov    dword ptr [ecx], eax
0766FE  mov    ecx, dword ptr [ebp - 0xc]
076701  mov    ebx, dword ptr [ebp - 0x5c]
076704  mov    esi, dword ptr [ebp - 0x58]
076707  mov    eax, dword ptr [ecx]
076709  add    dword ptr [0xbee88], eax
07670F  mov    eax, dword ptr [ecx + 4]
076712  add    dword ptr [0xbee8c], eax
076718  mov    eax, dword ptr [ecx + 8]
07671B  add    dword ptr [0xbee90], eax
076721  mov    eax, edi
076723  mov    edi, dword ptr [ebp - 0x54]
076726  mov    esp, ebp
076728  pop    ebp
076729  ret    
