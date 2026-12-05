07A440  mov    dword ptr [esp], esi
07A443  call   0x8efc8
07A448  mov    dword ptr [edi + 0xb0], eax
07A44E  mov    dword ptr [esp], esi
07A451  call   0x8ef94
07A456  and    eax, 0xffff
07A45B  mov    dword ptr [edi + 0x118], eax
07A461  jmp    0x7a470
07A463  nop    
07A464  mov    dword ptr [esp], 0xa005
07A46B  call   0x94fc4
07A470  mov    esi, dword ptr [ebp - 0x10]
07A473  mov    edi, dword ptr [ebp - 0xc]
07A476  mov    esp, ebp
07A478  pop    ebp
07A479  ret    
07A47A  nop    
07A47B  nop    
07A47C  push   ebp
07A47D  mov    ebp, esp
07A47F  sub    esp, 0x80
07A485  push   edi
07A486  push   esi
07A487  push   ebx
07A488  mov    ebx, dword ptr [ebp + 8]
07A48B  sub    esp, 0x10
07A48E  mov    dword ptr [esp], ebx
07A491  mov    edi, dword ptr [ebp + 0xc]
07A494  mov    dword ptr [esp + 4], edi
07A498  call   0x75590
07A49D  sub    esi, esi
07A49F  mov    byte ptr [0xaff30], 0
07A4A6  mov    byte ptr [0xaff31], 0
07A4AD  mov    dword ptr [ebx + 0x34], esi
07A4B0  mov    dword ptr [ebx + 0x30], esi
07A4B3  mov    dword ptr [ebx + 0x40], esi
07A4B6  mov    dword ptr [ebx + 0x2c], esi
07A4B9  mov    dword ptr [ebx + 0x48], 0x100
07A4C0  mov    dword ptr [ebx + 0x3c], esi
07A4C3  mov    dword ptr [ebx + 0x38], esi
07A4C6  mov    dword ptr [esp], edi
07A4C9  mov    dword ptr [esp + 4], 0x4f4d5441
07A4D1  mov    dword ptr [esp + 8], esi
07A4D5  call   0x90874
07A4DA  test   eax, eax
07A4DC  je     0x7a4ec
07A4DE  mov    dword ptr [esp], edi
07A4E1  call   0x8efc8
07A4E6  mov    dword ptr [ebx + 0x44], eax
07A4E9  jmp    0x7a4f8
07A4EB  nop    
07A4EC  mov    dword ptr [esp], 0xa002
07A4F3  call   0x94fc4
07A4F8  test   dword ptr [0xbee10], 0xfffffffe
07A502  jne    0x7a5ac
07A508  mov    dword ptr [ebp - 0x7c], esi
07A50B  mov    byte ptr [ebp - 0xf], 0
07A50F  mov    byte ptr [ebp - 0x29], 0
07A513  mov    byte ptr [ebp - 0x78], 0
07A517  mov    byte ptr [ebp - 0xc], 0
07A51B  lea    eax, [ebp - 0x7c]
07A51E  mov    dword ptr [esp], eax
07A521  mov    eax, 1
07A526  mov    dword ptr [esp + 4], 0xbb498
07A52E  mov    dword ptr [esp + 8], eax
07A532  mov    dword ptr [esp + 0xc], eax
07A536  call   0x8eab8
07A53B  mov    eax, dword ptr [ebp - 0x14]
07A53E  mov    dword ptr [ebp - 4], eax
07A541  mov    eax, dword ptr [0xbee10]
07A546  test   al, 1
07A548  je     0x7a554
07A54A  and    al, 0xfe
07A54C  mov    dword ptr [esp], eax
07A54F  call   0xa470e
07A554  lea    ecx, [0xbee10]
07A55A  mov    dword ptr [ecx], esi
07A55C  mov    eax, dword ptr [ebp - 4]
07A55F  mov    dword ptr [esp], eax
07A562  call   0xa4587
07A567  lea    ecx, [0xbee10]
07A56D  mov    dword ptr [ecx], eax
07A56F  test   eax, eax
07A571  je     0x7a577
07A573  or     al, 1
07A575  mov    dword ptr [ecx], eax
07A577  mov    ecx, dword ptr [0xbee10]
07A57D  lea    eax, [ebp - 0x7c]
07A580  and    cl, 0xfe
07A583  mov    dword ptr [esp], eax
07A586  mov    ax, ds
07A589  mov    dword ptr [esp + 4], ecx
07A58D  mov    dword ptr [esp + 8], eax
07A591  mov    eax, dword ptr [ebp - 4]
07A594  mov    dword ptr [esp + 0xc], eax
07A598  call   0x8ed74
07A59D  lea    eax, [ebp - 0x7c]
07A5A0  mov    dword ptr [esp], eax
07A5A3  mov    dword ptr [esp + 4], esi
07A5A7  call   0x8f320
07A5AC  sub    eax, eax
07A5AE  mov    dword ptr [ebp - 8], eax
07A5B1  mov    dword ptr [ebx + 0x50], eax
07A5B4  mov    dword ptr [ebp - 0xc], eax
07A5B7  mov    dword ptr [ebx + 0x54], eax
07A5BA  mov    ax, ds
07A5BD  mov    dword ptr [esp], edi
07A5C0  mov    dword ptr [esp + 4], 0x4c425453
07A5C8  mov    dword ptr [esp + 8], esi
07A5CC  mov    es, ax
07A5CF  call   0x90874
07A5D4  test   eax, eax
07A5D6  je     0x7a5f4
07A5D8  mov    dword ptr [esp], edi
07A5DB  call   0x8efc8
07A5E0  shl    eax, 8
07A5E3  mov    ecx, 0x64
07A5E8  mov    edx, eax
07A5EA  sar    edx, 0x1f
07A5ED  idiv   ecx
07A5EF  mov    dword ptr [ebx + 0x4c], eax
07A5F2  jmp    0x7a600
07A5F4  mov    dword ptr [esp], 0xa004
07A5FB  call   0x94fc4
07A600  mov    dword ptr [esp], edi
07A603  mov    dword ptr [esp + 4], 0x53524854
07A60B  mov    dword ptr [esp + 8], esi
07A60F  call   0x90874
07A614  test   eax, eax
07A616  je     0x7a680
07A618  mov    dword ptr [esp], edi
07A61B  call   0x8efc8
07A620  mov    dword ptr [ebx + 0x5c], eax
07A623  mov    dword ptr [ebp - 0x10], 0x22600
07A62A  mov    dword ptr [ebp - 0x14], 0x472
07A631  mov    dword ptr [ebp - 0x18], 0x347
07A638  mov    eax, dword ptr [ebp - 0x10]
07A63B  mov    dword ptr [ebx + 0x60], eax
07A63E  mov    eax, dword ptr [ebx + 0x60]
07A641  mov    dword ptr [esp], eax
07A644  mov    eax, dword ptr [ebx + 0x5c]
07A647  mov    dword ptr [esp + 4], eax
07A64B  call   0x15dab
07A650  mov    dword ptr [ebx + 0x60], eax
07A653  mov    eax, dword ptr [ebx + 0x60]
07A656  mov    dword ptr [esp], eax
07A659  mov    eax, dword ptr [ebp - 0x14]
07A65C  mov    dword ptr [esp + 4], eax
07A660  call   0x15dab
07A665  mov    dword ptr [ebx + 0x60], eax
07A668  mov    eax, dword ptr [ebx + 0x60]
07A66B  mov    dword ptr [esp], eax
07A66E  mov    eax, dword ptr [ebp - 0x18]
07A671  mov    dword ptr [esp + 4], eax
07A675  call   0x15d98
07A67A  mov    dword ptr [ebx + 0x60], eax
07A67D  jmp    0x7a68c
07A67F  nop    
07A680  mov    dword ptr [esp], 0xa003
07A687  call   0x94fc4
07A68C  mov    dword ptr [esp], ebx
07A68F  mov    dword ptr [esp + 4], edi
07A693  call   0x7a24c
07A698  mov    ebx, dword ptr [ebp - 0x8c]
07A69E  mov    esi, dword ptr [ebp - 0x88]
07A6A4  mov    edi, dword ptr [ebp - 0x84]
07A6AA  mov    esp, ebp
07A6AC  pop    ebp
07A6AD  ret    
07A6AE  nop    
07A6AF  nop    
07A6B0  push   ebp
07A6B1  mov    ebp, esp
07A6B3  sub    esp, 0x41c
07A6B9  push   edi
07A6BA  push   esi
07A6BB  push   ebx
07A6BC  mov    ebx, dword ptr [ebp + 8]
07A6BF  sub    esp, 0x1c
07A6C2  mov    dword ptr [esp], ebx
07A6C5  call   0x75e38
07A6CA  mov    eax, dword ptr [eax]
07A6CC  mov    dword ptr [ebp - 0x58], eax
07A6CF  mov    dword ptr [esp], ebx
07A6D2  call   0x758d4
07A6D7  lea    esi, [ebx + 8]
07A6DA  lea    ecx, [ebp - 0x6c]
07A6DD  mov    eax, dword ptr [esi]
07A6DF  mov    dword ptr [ebp - 0x6c], eax
07A6E2  mov    eax, dword ptr [esi + 4]
07A6E5  mov    dword ptr [ebp - 0x68], eax
07A6E8  mov    eax, dword ptr [esi + 8]
07A6EB  mov    dword ptr [ebp - 0x64], eax
07A6EE  mov    dword ptr [esp], ecx
07A6F1  call   0x16e94
07A6F6  mov    dword ptr [esp], ebx
07A6F9  call   0x75930
07A6FE  mov    edi, eax
07A700  mov    ecx, dword ptr [ebp - 0x6c]
07A703  mov    dword ptr [ebp - 0xac], ecx
07A709  mov    eax, dword ptr [ebp - 0x68]
07A70C  mov    dword ptr [ebp - 0xa8], eax
07A712  mov    eax, dword ptr [ebp - 0x64]
07A715  mov    dword ptr [ebp - 0xa4], eax
07A71B  mov    dword ptr [esp], ecx
07A71E  mov    eax, dword ptr [edi]
07A720  mov    dword ptr [esp + 4], eax
07A724  call   0x15dab
07A729  mov    dword ptr [ebp - 0xac], eax
07A72F  mov    eax, dword ptr [ebp - 0xa8]
07A735  mov    dword ptr [esp], eax
07A738  mov    eax, dword ptr [edi]
07A73A  mov    dword ptr [esp + 4], eax
07A73E  call   0x15dab
07A743  mov    dword ptr [ebp - 0xa8], eax
07A749  mov    eax, dword ptr [ebp - 0xa4]
07A74F  mov    dword ptr [esp], eax
07A752  mov    eax, dword ptr [edi]
07A754  mov    dword ptr [esp + 4], eax
07A758  call   0x15dab
07A75D  mov    dword ptr [ebp - 0xa4], eax
07A763  mov    ecx, dword ptr [ebp - 0xac]
07A769  mov    dword ptr [ebp - 0x8c], ecx
07A76F  mov    ecx, dword ptr [ebp - 0xa8]
07A775  mov    dword ptr [ebp - 0x88], ecx
07A77B  mov    dword ptr [ebp - 0x84], eax
07A781  mov    dword ptr [esp], ebx
07A784  call   0x75e30
07A789  mov    edi, eax
07A78B  mov    ecx, dword ptr [ebp - 0x8c]
