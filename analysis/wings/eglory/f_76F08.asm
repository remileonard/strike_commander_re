076F08  push   ebp
076F09  mov    ebp, esp
076F0B  sub    esp, 0x60
076F0E  push   edi
076F0F  push   esi
076F10  push   ebx
076F11  mov    esi, dword ptr [ebp + 0x10]
076F14  sub    esp, 0x10
076F17  mov    dword ptr [esi + 8], 0
076F1E  mov    dword ptr [esp], esi
076F21  call   0x16e94
076F26  mov    eax, dword ptr [esi + 4]
076F29  lea    edi, [ebp - 0x44]
076F2C  mov    dword ptr [ebp - 0x14], eax
076F2F  mov    eax, dword ptr [esi]
076F31  neg    eax
076F33  mov    dword ptr [ebp - 0x1c], eax
076F36  mov    dword ptr [ebp - 0x18], eax
076F39  mov    eax, dword ptr [ebp - 0x18]
076F3C  mov    dword ptr [ebp - 0x10], eax
076F3F  sub    eax, eax
076F41  mov    dword ptr [ebp - 0x1c], eax
076F44  sub    ebx, ebx
076F46  mov    dword ptr [ebp - 0xc], eax
076F49  mov    dword ptr [esp], edi
076F4C  mov    dword ptr [esp + 4], 0
076F54  lea    eax, [ebp - 0x14]
076F57  mov    dword ptr [esp + 8], eax
076F5B  mov    dword ptr [esp + 0xc], esi
076F5F  call   0x17cf4
076F64  mov    esi, dword ptr [ebp + 8]
076F67  mov    eax, dword ptr [esi]
076F69  mov    dword ptr [esp], eax
076F6C  mov    dword ptr [esp + 4], edi
076F70  mov    eax, dword ptr [eax + 0xc]
076F73  call   dword ptr [eax + 0x44]
076F76  mov    dword ptr [ebp - 0xc], ebx
076F79  mov    dword ptr [ebp - 0x14], ebx
076F7C  mov    eax, dword ptr [ebp + 0x14]
076F7F  mov    dword ptr [ebp - 0x10], eax
076F82  lea    eax, [ebp - 0x14]
076F85  mov    dword ptr [esp], eax
076F88  mov    dword ptr [esp + 4], edi
076F8C  call   0x16428
076F91  mov    eax, dword ptr [ebp - 0x14]
076F94  mov    dword ptr [esi + 8], eax
076F97  mov    eax, dword ptr [ebp - 0x10]
076F9A  mov    dword ptr [esi + 0xc], eax
076F9D  mov    eax, dword ptr [ebp - 0xc]
076FA0  mov    dword ptr [esi + 0x10], eax
076FA3  mov    eax, dword ptr [ebp + 0x14]
076FA6  mov    dword ptr [esi + 0x70], eax
076FA9  mov    dword ptr [esp], esi
076FAC  mov    eax, dword ptr [esi + 0x28]
076FAF  call   dword ptr [eax + 0x54]
076FB2  mov    edi, dword ptr [ebp + 0xc]
076FB5  mov    edx, dword ptr [edi]
076FB7  mov    dword ptr [ebp - 0x14], edx
076FBA  mov    eax, dword ptr [edi + 4]
076FBD  mov    dword ptr [ebp - 4], eax
076FC0  mov    dword ptr [ebp - 0x10], eax
076FC3  mov    eax, dword ptr [esi]
076FC5  mov    ecx, dword ptr [edi + 8]
076FC8  sub    edx, dword ptr [eax + 0x18]
076FCB  mov    dword ptr [ebp - 0x14], edx
076FCE  mov    edx, dword ptr [ebp - 4]
076FD1  sub    edx, dword ptr [eax + 0x1c]
076FD4  mov    dword ptr [ebp - 0x10], edx
076FD7  sub    ecx, dword ptr [eax + 0x20]
076FDA  mov    dword ptr [ebp - 0xc], ecx
076FDD  lea    eax, [ebp - 0x14]
076FE0  mov    dword ptr [esp], eax
076FE3  call   0x1fe3c
076FE8  mov    dword ptr [ebp - 0x4c], eax
076FEB  mov    ecx, dword ptr [esi + 0x70]
076FEE  mov    dword ptr [ebp - 0x4c], ecx
076FF1  mov    dword ptr [ebp - 0x50], eax
076FF4  mov    eax, dword ptr [ebp - 0x50]
076FF7  mov    dword ptr [esp], eax
076FFA  mov    eax, dword ptr [ebp - 0x4c]
076FFD  mov    dword ptr [esp + 4], eax
077001  call   0x15d98
077006  mov    dword ptr [ebp - 0x50], eax
077009  mov    ecx, dword ptr [0xbee14]
07700F  mov    dword ptr [ebp - 0x54], ecx
077012  mov    dword ptr [esp], ecx
077015  mov    dword ptr [esp + 4], eax
077019  call   0x15dab
07701E  mov    dword ptr [ebp - 0x54], eax
077021  mov    dword ptr [esp], 0x2fd
077028  call   0x29be0
07702D  test   eax, eax
07702F  jne    0x77041
077031  mov    dword ptr [esp], 0x1a7
077038  call   0x29be0
07703D  test   eax, eax
07703F  je     0x77048
077041  sub    eax, eax
077043  mov    dword ptr [ebp - 0x5c], eax
077046  jmp    0x7704b
077048  mov    eax, dword ptr [esi + 0x74]
07704B  mov    dword ptr [ebp - 0x58], eax
07704E  mov    eax, dword ptr [ebp - 0x58]
077051  mov    dword ptr [esp], eax
077054  mov    eax, dword ptr [ebp - 0x50]
077057  mov    dword ptr [esp + 4], eax
07705B  call   0x15dab
077060  add    eax, dword ptr [ebp - 0x54]
077063  mov    dword ptr [ebp - 0x58], eax
077066  mov    ecx, dword ptr [esi + 0xf4]
07706C  cmp    dword ptr [ebp - 0x58], ecx
07706F  jle    0x7707c
077071  mov    dword ptr [esi + 0xf4], ebx
077077  jmp    0x77082
077079  nop    
07707A  nop    
07707B  nop    
07707C  sub    dword ptr [esi + 0xf4], eax
077082  mov    ecx, dword ptr [0xbee18]
077088  test   ecx, ecx
07708A  setg   al
07708D  shl    eax, 0x18
077090  sar    eax, 0x18
077093  test   al, al
077095  je     0x770d6
077097  mov    dword ptr [ebp - 0x5c], ecx
07709A  mov    dword ptr [esp], ecx
07709D  mov    eax, dword ptr [ebp - 0x50]
0770A0  mov    dword ptr [esp + 4], eax
0770A4  call   0x15dab
0770A9  mov    ecx, eax
0770AB  mov    dword ptr [ebp - 0x5c], ecx
0770AE  cmp    ecx, dword ptr [esi + 0xfc]
0770B4  setg   al
0770B7  shl    eax, 0x18
0770BA  sar    eax, 0x18
0770BD  test   al, al
0770BF  je     0x770d0
0770C1  sub    eax, eax
0770C3  mov    dword ptr [ebp - 0x60], eax
0770C6  mov    dword ptr [esi + 0xfc], eax
0770CC  jmp    0x770d6
0770CE  nop    
0770CF  nop    
0770D0  sub    dword ptr [esi + 0xfc], ecx
0770D6  mov    eax, dword ptr [esi]
0770D8  mov    ecx, dword ptr [edi]
0770DA  mov    dword ptr [eax + 0x18], ecx
0770DD  mov    ecx, dword ptr [edi + 4]
0770E0  mov    dword ptr [eax + 0x1c], ecx
0770E3  mov    ecx, dword ptr [edi + 8]
0770E6  mov    dword ptr [eax + 0x20], ecx
0770E9  mov    dword ptr [esp], eax
0770EC  mov    eax, dword ptr [eax + 0xc]
0770EF  call   dword ptr [eax + 0xc]
0770F2  mov    dword ptr [esi + 0x34], ebx
0770F5  mov    dword ptr [esi + 0x30], ebx
0770F8  mov    dword ptr [esi + 0x2c], ebx
0770FB  mov    byte ptr [esi + 0x20], 0
0770FF  mov    dword ptr [esp], esi
077102  mov    dword ptr [esp + 4], 0xa
07710A  call   0x75c2c
07710F  mov    eax, dword ptr [eax]
077111  mov    dword ptr [esi + 0x58], eax
077114  mov    ebx, dword ptr [ebp - 0x6c]
077117  mov    esi, dword ptr [ebp - 0x68]
07711A  mov    edi, dword ptr [ebp - 0x64]
07711D  mov    esp, ebp
07711F  pop    ebp
077120  ret    
