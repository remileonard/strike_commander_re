075E7C  push   ebp
075E7D  mov    ebp, esp
075E7F  sub    esp, 0x34
075E82  push   edi
075E83  push   esi
075E84  push   ebx
075E85  sub    esp, 0xc
075E88  cmp    byte ptr [0xb0001], 0
075E8F  je     0x75e98
075E91  mov    byte ptr [0xb0001], 0
075E98  mov    esi, dword ptr [ebp + 8]
075E9B  mov    dword ptr [esp], esi
075E9E  call   0x75064
075EA3  mov    dword ptr [ebp - 8], eax
075EA6  mov    dword ptr [esp], esi
075EA9  call   0x75e38
075EAE  mov    eax, dword ptr [eax]
075EB0  mov    dword ptr [ebp - 0x10], eax
075EB3  mov    dword ptr [esp], esi
075EB6  call   0x758d4
075EBB  mov    eax, dword ptr [eax]
075EBD  mov    dword ptr [ebp - 0x14], eax
075EC0  mov    dword ptr [esp], esi
075EC3  call   0x75930
075EC8  mov    eax, dword ptr [eax]
075ECA  mov    dl, byte ptr [0xbcc60]
075ED0  mov    dword ptr [ebp - 0x18], eax
075ED3  mov    eax, dword ptr [esi + 0x9c]
075ED9  sar    eax, 3
075EDC  mov    dword ptr [ebp - 0xc], eax
075EDF  xor    eax, eax
075EE1  mov    al, byte ptr [esi + 0x84]
075EE7  shl    eax, 8
075EEA  mov    dword ptr [ebp - 0x2c], eax
075EED  mov    ecx, dword ptr [ebp - 0x2c]
075EF0  lea    eax, [ecx + 0x600]
075EF6  mov    dword ptr [ebp - 4], eax
075EF9  mov    edi, dword ptr [esi]
075EFB  test   dl, dl
075EFD  je     0x75fb8
075F03  cmp    edi, dword ptr [0xbd9c0]
075F09  jne    0x75fb8
075F0F  mov    ebx, dword ptr [ebp - 0x10]
075F12  cmp    ebx, dword ptr [ebp - 4]
075F15  jg     0x75f24
075F17  mov    eax, dword ptr [ebp - 4]
075F1A  neg    eax
075F1C  cmp    ebx, eax
075F1E  jge    0x75fb8
075F24  cmp    dword ptr [edi + 0x20], 0x500
075F2B  jle    0x75fb8
075F31  mov    al, byte ptr [esi + 0x104]
075F37  mov    cl, byte ptr [esi + 0x20]
075F3A  test   al, 8
075F3C  jne    0x75f80
075F3E  test   cl, cl
075F40  jne    0x75f80
075F42  test   al, 0x10
075F44  jne    0x75f80
075F46  cmp    byte ptr [0xaf52a], 0
075F4D  jne    0x75f80
075F4F  mov    dword ptr [ebp - 0x30], 0x200
075F56  mov    dword ptr [esp], 0xbce38
075F5D  mov    dword ptr [esp + 4], 0xbb184
075F65  mov    eax, dword ptr [ebp - 0x30]
075F68  mov    dword ptr [esp + 8], eax
075F6C  call   0x58850
075F71  mov    cl, byte ptr [esi + 0x20]
075F74  mov    al, byte ptr [esi + 0x104]
075F7A  mov    dl, byte ptr [0xbcc60]
075F80  mov    dword ptr [0xbee80], 0
075F8A  mov    dword ptr [0xbee7c], 0
075F94  mov    dword ptr [0xbee78], 0
075F9E  test   cl, cl
075FA0  sete   cl
075FA3  and    cl, 1
075FA6  shl    cl, 3
075FA9  and    al, 0xf7
075FAB  or     al, cl
075FAD  mov    byte ptr [esi + 0x104], al
075FB3  jmp    0x76119
075FB8  cmp    edi, dword ptr [0xbd9c0]
075FBE  jne    0x76002
075FC0  mov    al, byte ptr [esi + 0x104]
075FC6  mov    edx, eax
075FC8  and    dl, 8
075FCB  cmp    dl, 8
075FCE  jne    0x76002
075FD0  test   al, 0x10
075FD2  jne    0x76002
075FD4  cmp    byte ptr [0xaf52a], 0
075FDB  jne    0x76002
075FDD  mov    dword ptr [ebp - 0x30], 0x200
075FE4  mov    dword ptr [esp], 0xbce38
075FEB  mov    dword ptr [esp + 4], 0xbb190
075FF3  mov    eax, dword ptr [ebp - 0x30]
075FF6  mov    dword ptr [esp + 8], eax
075FFA  call   0x58850
075FFF  mov    ecx, dword ptr [ebp - 0x2c]
076002  mov    edi, dword ptr [ebp - 0x10]
076005  cmp    edi, dword ptr [ebp - 4]
076008  jle    0x76014
07600A  mov    edx, dword ptr [ebp - 4]
07600D  mov    dword ptr [ebp - 0x10], edx
076010  jmp    0x7601f
076012  nop    
076013  nop    
076014  mov    edx, dword ptr [ebp - 4]
076017  neg    edx
076019  cmp    edi, edx
07601B  jl     0x7600d
07601D  mov    edx, edi
07601F  cmp    edx, ecx
076021  jle    0x76030
076023  mov    eax, ecx
076025  sub    eax, edx
076027  sar    eax, 1
076029  add    eax, ecx
07602B  jmp    0x7603c
07602D  nop    
07602E  nop    
07602F  nop    
076030  mov    eax, ecx
076032  neg    eax
076034  cmp    edx, eax
076036  jge    0x7603f
076038  sub    eax, edx
07603A  sub    eax, ecx
07603C  mov    dword ptr [ebp - 0x10], eax
07603F  mov    eax, dword ptr [esi + 0xa0]
076045  mov    dword ptr [ebp - 0x30], eax
076048  mov    eax, dword ptr [ebp - 0x30]
07604B  mov    dword ptr [esp], eax
07604E  mov    eax, dword ptr [ebp - 0x10]
076051  mov    dword ptr [esp + 4], eax
076055  call   0x15dab
07605A  add    eax, dword ptr [esi + 0x9c]
076060  mov    dword ptr [ebp - 0x30], eax
076063  mov    dword ptr [esp], eax
076066  mov    eax, dword ptr [ebp - 0x18]
076069  mov    dword ptr [esp + 4], eax
07606D  call   0x15dab
076072  mov    dword ptr [ebp - 0x30], eax
076075  mov    dword ptr [esp], eax
076078  mov    eax, dword ptr [0xbee28]
07607D  mov    dword ptr [esp + 4], eax
076081  call   0x15dab
076086  mov    ecx, dword ptr [ebp - 8]
076089  mov    dword ptr [ebp - 0x30], eax
07608C  mov    dword ptr [0xbee78], 0
076096  mov    eax, dword ptr [ecx + 8]
076099  neg    eax
07609B  mov    dword ptr [0xbee7c], eax
0760A0  mov    eax, dword ptr [ebp - 8]
0760A3  mov    eax, dword ptr [eax + 4]
0760A6  mov    dword ptr [0xbee80], eax
0760AB  mov    dword ptr [esp], 0xbee78
0760B2  call   0x16e94
0760B7  mov    eax, dword ptr [ebp - 0x30]
0760BA  mov    dword ptr [ebp - 0x34], eax
0760BD  mov    eax, dword ptr [0xbee78]
0760C2  mov    dword ptr [esp], eax
0760C5  mov    edi, dword ptr [ebp - 0x34]
0760C8  mov    dword ptr [esp + 4], edi
0760CC  call   0x15dab
0760D1  mov    dword ptr [0xbee78], eax
0760D6  lea    eax, [0xbee78]
0760DC  mov    eax, dword ptr [eax + 4]
0760DF  mov    dword ptr [esp], eax
0760E2  mov    dword ptr [esp + 4], edi
0760E6  call   0x15dab
0760EB  lea    ecx, [0xbee78]
0760F1  mov    dword ptr [ecx + 4], eax
0760F4  mov    eax, dword ptr [ecx + 8]
0760F7  mov    dword ptr [esp], eax
0760FA  mov    dword ptr [esp + 4], edi
0760FE  call   0x15dab
076103  lea    ecx, [0xbee78]
076109  mov    dword ptr [ecx + 8], eax
07610C  and    byte ptr [esi + 0x104], 0xf7
076113  mov    dl, byte ptr [0xbcc60]
076119  test   dl, dl
07611B  je     0x76154
07611D  mov    eax, dword ptr [0xbd9c0]
076122  cmp    dword ptr [esi], eax
076124  jne    0x76154
076126  mov    ecx, dword ptr [ebp - 0x14]
076129  cmp    ecx, dword ptr [ebp - 4]
07612C  jg     0x76137
07612E  mov    eax, dword ptr [ebp - 4]
076131  neg    eax
076133  cmp    ecx, eax
076135  jge    0x76154
076137  mov    dword ptr [ebp - 0x1c], 0
07613E  mov    dword ptr [ebp - 0x20], 0
076145  mov    dword ptr [ebp - 0x24], 0
07614C  jmp    0x761eb
076151  nop    
076152  nop    
076153  nop    
076154  mov    eax, dword ptr [ebp - 0xc]
076157  mov    dword ptr [ebp - 0x30], eax
07615A  mov    eax, dword ptr [ebp - 0x30]
07615D  mov    dword ptr [esp], eax
076160  mov    eax, dword ptr [ebp - 0x14]
076163  mov    dword ptr [esp + 4], eax
076167  call   0x15dab
07616C  mov    dword ptr [ebp - 0x30], eax
07616F  mov    dword ptr [esp], eax
076172  mov    eax, dword ptr [ebp - 0x18]
076175  mov    dword ptr [esp + 4], eax
076179  call   0x15dab
07617E  mov    ecx, dword ptr [ebp - 8]
076181  mov    dword ptr [ebp - 0x30], eax
076184  mov    eax, dword ptr [ecx + 4]
076187  mov    dword ptr [ebp - 0x24], eax
07618A  mov    eax, dword ptr [ecx]
07618C  neg    eax
07618E  mov    dword ptr [ebp - 0x1c], 0
076195  mov    dword ptr [ebp - 0x20], eax
076198  lea    eax, [ebp - 0x24]
07619B  mov    dword ptr [esp], eax
07619E  call   0x16e94
0761A3  mov    eax, dword ptr [ebp - 0x30]
0761A6  mov    dword ptr [ebp - 0x34], eax
0761A9  mov    eax, dword ptr [ebp - 0x24]
0761AC  mov    dword ptr [esp], eax
0761AF  mov    esi, dword ptr [ebp - 0x34]
0761B2  mov    dword ptr [esp + 4], esi
0761B6  call   0x15dab
0761BB  mov    dword ptr [ebp - 0x24], eax
0761BE  lea    eax, [ebp - 0x24]
0761C1  mov    eax, dword ptr [eax + 4]
0761C4  mov    dword ptr [esp], eax
0761C7  mov    dword ptr [esp + 4], esi
0761CB  call   0x15dab
0761D0  lea    ecx, [ebp - 0x24]
0761D3  mov    dword ptr [ecx + 4], eax
0761D6  mov    eax, dword ptr [ecx + 8]
0761D9  mov    dword ptr [esp], eax
0761DC  mov    dword ptr [esp + 4], esi
0761E0  call   0x15dab
0761E5  lea    ecx, [ebp - 0x24]
0761E8  mov    dword ptr [ecx + 8], eax
0761EB  mov    eax, dword ptr [ebp - 0x24]
0761EE  mov    ebx, dword ptr [ebp - 0x40]
0761F1  add    dword ptr [0xbee78], eax
0761F7  mov    eax, dword ptr [ebp - 0x20]
0761FA  add    dword ptr [0xbee7c], eax
076200  mov    eax, dword ptr [ebp - 0x1c]
076203  add    dword ptr [0xbee80], eax
076209  mov    esi, dword ptr [ebp - 0x3c]
07620C  mov    edi, dword ptr [ebp - 0x38]
07620F  lea    eax, [0xbee78]
076215  mov    esp, ebp
076217  pop    ebp
076218  ret    
