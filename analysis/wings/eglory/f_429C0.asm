0429C0  push   ebp
0429C1  mov    ebp, esp
0429C3  sub    esp, 0x88
0429C9  mov    eax, dword ptr [ebp + 0x18]
0429CC  push   edi
0429CD  push   esi
0429CE  mov    ecx, dword ptr [eax + 0x40]
0429D1  push   ebx
0429D2  mov    dword ptr [ebp - 0x28], ecx
0429D5  mov    ecx, dword ptr [eax + 0x44]
0429D8  mov    dword ptr [ebp - 0x2c], ecx
0429DB  mov    ecx, dword ptr [eax + 0x48]
0429DE  mov    dword ptr [ebp - 0x30], ecx
0429E1  mov    eax, dword ptr [eax + 0x4c]
0429E4  mov    dword ptr [ebp - 0x34], eax
0429E7  mov    eax, dword ptr [ebp + 8]
0429EA  sub    esp, 0x18
0429ED  cmp    dword ptr [eax], 0
0429F0  je     0x42ca8
0429F6  mov    esi, dword ptr [ebp + 0xc]
0429F9  mov    dword ptr [esp], esi
0429FC  mov    eax, dword ptr [esi + 0xc]
0429FF  call   dword ptr [eax + 0x40]
042A02  lea    ecx, [ebp - 0x5c]
042A05  mov    dword ptr [esp], ecx
042A08  mov    dword ptr [esp + 4], eax
042A0C  call   0x17d30
042A11  mov    eax, dword ptr [ebp + 8]
042A14  mov    eax, dword ptr [eax]
042A16  test   eax, eax
042A18  je     0x42a20
042A1A  mov    al, byte ptr [eax + 0x74]
042A1D  jmp    0x42a22
042A20  mov    al, 0x1d
042A22  cmp    al, 8
042A24  jne    0x42d40
042A2A  cmp    dword ptr [ebp - 0x28], 0
042A2E  sete   al
042A31  shl    eax, 0x18
042A34  sar    eax, 0x18
042A37  test   al, al
042A39  je     0x42ca8
042A3F  cmp    dword ptr [0xbcdf0], 0xaa
042A49  jge    0x42ca8
042A4F  mov    edi, dword ptr [ebp + 0x14]
042A52  mov    eax, dword ptr [edi + 0x18]
042A55  mov    ecx, dword ptr [edi + 0x20]
042A58  shl    eax, 2
042A5B  mov    ebx, dword ptr [eax + ecx - 4]
042A5F  call   0xa47b4
042A64  mov    ecx, 0x3e8
042A69  mov    edx, eax
042A6B  sar    edx, 0x1f
042A6E  idiv   ecx
042A70  cmp    dword ptr [0xbd9c0], esi
042A76  jne    0x42a80
042A78  mov    ecx, dword ptr [0xaeb00]
042A7E  jmp    0x42a86
042A80  mov    ecx, dword ptr [0xaeafc]
042A86  cmp    ecx, eax
042A88  jge    0x42ca8
042A8E  lea    edx, [0xbe294]
042A94  mov    al, 1
042A96  test   ebx, ebx
042A98  je     0x42ac4
042A9A  cmp    byte ptr [0xbcc63], 0
042AA1  jne    0x42ac4
042AA3  mov    dword ptr [esp], edx
042AA6  mov    dword ptr [esp + 4], ebx
042AAA  mov    dword ptr [esp + 8], 1
042AB2  mov    dword ptr [esp + 0xc], eax
042AB6  call   0x40e48
042ABB  mov    ebx, eax
042ABD  jmp    0x42b68
042AC4  mov    ecx, dword ptr [ebp + 8]
042AC7  mov    dword ptr [esp], edx
042ACA  add    ecx, 4
042ACD  mov    dword ptr [esp + 4], ecx
042AD1  mov    dword ptr [esp + 8], 1
042AD9  mov    dword ptr [esp + 0xc], eax
042ADD  call   0x40d3c
042AE2  mov    dword ptr [ebp - 0x10], eax
042AE5  lea    ebx, [ebp - 0x84]
042AEB  mov    dword ptr [esp], ebx
042AEE  lea    eax, [ebp - 0x5c]
042AF1  mov    dword ptr [esp + 4], eax
042AF5  call   0x17d30
042AFA  lea    eax, [ebp - 0x88]
042B00  mov    dword ptr [ebp - 0x88], 0xf00
042B0A  mov    dword ptr [esp], ebx
042B0D  mov    dword ptr [esp + 4], eax
042B11  call   0x17db8
042B16  mov    eax, dword ptr [ebp - 0x10]
042B19  mov    dword ptr [esp], eax
042B1C  mov    dword ptr [esp + 4], ebx
042B20  mov    eax, dword ptr [eax + 0xc]
042B23  call   dword ptr [eax + 0x44]
042B26  mov    ebx, dword ptr [ebp - 0x10]
042B29  mov    eax, dword ptr [edi + 4]
042B2C  add    ebx, 0x18
042B2F  mov    dword ptr [ebx], eax
042B31  mov    eax, dword ptr [edi + 8]
042B34  mov    dword ptr [ebx + 4], eax
042B37  mov    eax, dword ptr [edi + 0xc]
042B3A  mov    dword ptr [ebx + 8], eax
042B3D  mov    dword ptr [esp], ebx
042B40  lea    eax, [ebp - 0x5c]
042B43  mov    dword ptr [esp + 4], eax
042B47  call   0x16428
042B4C  mov    eax, dword ptr [ebx]
042B4E  add    eax, dword ptr [esi + 0x18]
042B51  mov    dword ptr [ebx], eax
042B53  mov    eax, dword ptr [ebx + 4]
042B56  add    eax, dword ptr [esi + 0x1c]
042B59  mov    dword ptr [ebx + 4], eax
042B5C  mov    eax, dword ptr [ebx + 8]
042B5F  add    eax, dword ptr [esi + 0x20]
042B62  mov    dword ptr [ebx + 8], eax
042B65  mov    ebx, dword ptr [ebp - 0x10]
042B68  test   ebx, ebx
042B6A  je     0x42ca8
042B70  cmp    dword ptr [0xbd9c0], esi
042B76  jne    0x42b80
042B78  inc    dword ptr [0xaeb00]
042B7E  jmp    0x42b86
042B80  inc    dword ptr [0xaeafc]
042B86  mov    dword ptr [esp], 0xbcdf8
042B8D  mov    dword ptr [esp + 4], ebx
042B91  call   0x21038
042B96  mov    eax, dword ptr [ebp + 0x18]
042B99  add    eax, 0x24
042B9C  mov    dword ptr [esp], eax
042B9F  mov    dword ptr [esp + 4], ebx
042BA3  call   0x4116c
042BA8  mov    eax, dword ptr [ebp + 8]
042BAB  mov    al, byte ptr [eax + 0x14]
042BAE  mov    byte ptr [ebx + 0x88], al
042BB4  lea    eax, [ebp - 0x6c]
042BB7  mov    dword ptr [esp], eax
042BBA  mov    dword ptr [esp + 4], esi
042BBE  mov    eax, dword ptr [esi + 0xc]
042BC1  call   dword ptr [eax + 0x54]
042BC4  mov    dword ptr [esp], ebx
042BC7  lea    eax, [ebp - 0x6c]
042BCA  mov    dword ptr [esp + 4], eax
042BCE  mov    eax, dword ptr [ebx + 0xc]
042BD1  call   dword ptr [eax + 0x58]
042BD4  lea    eax, [ebx + 0x70]
042BD7  mov    dword ptr [esp], eax
042BDA  mov    dword ptr [esp + 4], 0
042BE2  call   0x4116c
042BE7  lea    eax, [ebx + 0x74]
042BEA  mov    dword ptr [esp], eax
042BED  mov    dword ptr [esp + 4], esi
042BF1  call   0x4116c
042BF6  mov    eax, dword ptr [ebx + 0x68]
042BF9  mov    byte ptr [eax + 0x48], 0
042BFD  mov    eax, dword ptr [ebp + 8]
042C00  mov    byte ptr [eax + 0x14], 0x14
042C04  mov    eax, dword ptr [ebx + 0x68]
042C07  add    eax, 0x44
042C0A  mov    dword ptr [esp], eax
042C0D  mov    dword ptr [esp + 4], esi
042C11  call   0x4116c
042C16  cmp    byte ptr [0xbcc63], 0
042C1D  jne    0x42c34
042C1F  dec    dword ptr [edi + 0x18]
042C22  mov    eax, dword ptr [ebp + 0x18]
042C25  mov    dword ptr [esp], eax
042C28  mov    eax, dword ptr [eax + 0x2c]
042C2B  mov    dword ptr [esp + 4], eax
042C2F  call   0x4301c
042C34  mov    eax, dword ptr [ebp + 8]
042C37  mov    eax, dword ptr [eax]
042C39  cmp    byte ptr [eax + 0x7a], 0
042C3D  jne    0x42c5b
042C3F  mov    dword ptr [esp], 0xbce10
042C46  mov    dword ptr [esp + 4], esi
042C4A  mov    dword ptr [esp + 8], ebx
042C4E  mov    dword ptr [esp + 0xc], 0
042C56  call   0x1a950
042C5B  mov    eax, dword ptr [ebx + 0x14]
042C5E  mov    eax, dword ptr [eax + 0x88]
042C64  mov    dword ptr [ebp - 0x28], eax
042C67  mov    al, 1
042C69  jmp    0x42d0e
042C70  cmp    dword ptr [0xbcdf0], 0xaa
042C7A  jge    0x42ca8
042C7C  mov    eax, dword ptr [ebp + 8]
042C7F  mov    dword ptr [esp], eax
042C82  mov    dword ptr [esp + 4], esi
042C86  mov    eax, dword ptr [ebp + 0x10]
042C89  mov    dword ptr [esp + 8], eax
042C8D  mov    eax, dword ptr [ebp + 0x14]
042C90  mov    dword ptr [esp + 0xc], eax
042C94  mov    eax, dword ptr [ebp + 0x18]
042C97  mov    dword ptr [esp + 0x10], eax
042C9B  mov    dword ptr [esp + 0x14], 1
042CA3  call   0x4145c
042CA8  sub    eax, eax
042CAA  jmp    0x42d0e
042CAC  cmp    byte ptr [ecx + 0x294], 0
042CB3  jne    0x42cef
042CB5  cmp    byte ptr [ecx + 0x210], 0
042CBC  je     0x42cef
042CBE  cmp    dword ptr [ecx + 0x2b0], 4
042CC5  jne    0x42cef
042CC7  cmp    byte ptr [ecx + 0x20d], 0
042CCE  jne    0x42cef
042CD0  mov    byte ptr [ecx + 0x294], 2
042CD7  mov    dword ptr [ecx + 0x2a0], edi
042CDD  mov    eax, dword ptr [0xb0b2c]
042CE2  mov    dword ptr [ecx + 0x29c], eax
042CE8  mov    byte ptr [ecx + 0x298], 1
042CEF  inc    word ptr [ecx + 0x2a4]
042CF6  mov    dword ptr [esp], esi
042CF9  mov    eax, dword ptr [esi + 0xc]
042CFC  call   dword ptr [eax + 0x38]
042CFF  cmp    al, 6
042D01  jne    0x42d0b
042D03  mov    dword ptr [esp], esi
042D06  call   0x3adc4
042D0B  mov    eax, dword ptr [ebp - 8]
042D0E  mov    edx, dword ptr [ebp + 0x18]
042D11  mov    ecx, dword ptr [ebp - 0x28]
042D14  mov    dword ptr [edx + 0x40], ecx
042D17  mov    ecx, dword ptr [ebp - 0x2c]
042D1A  mov    dword ptr [edx + 0x44], ecx
042D1D  mov    ecx, dword ptr [ebp - 0x30]
042D20  mov    dword ptr [edx + 0x48], ecx
042D23  mov    ecx, dword ptr [ebp - 0x34]
042D26  mov    dword ptr [edx + 0x4c], ecx
042D29  mov    ebx, dword ptr [ebp - 0x94]
042D2F  mov    esi, dword ptr [ebp - 0x90]
042D35  mov    edi, dword ptr [ebp - 0x8c]
042D3B  mov    esp, ebp
042D3D  pop    ebp
042D3E  ret    
042D40  cmp    al, 9
042D42  je     0x42c70
042D48  cmp    al, 0xd
042D4A  jne    0x42ca8
042D50  cmp    dword ptr [ebp - 0x30], 0
042D54  sete   al
042D57  shl    eax, 0x18
042D5A  sar    eax, 0x18
042D5D  test   al, al
042D5F  je     0x42ca8
042D65  cmp    dword ptr [0xbcdf0], 0xbe
042D6F  jge    0x42ca8
042D75  call   0xa47b4
042D7A  mov    edx, eax
042D7C  mov    ecx, 0x1f4
042D81  sar    edx, 0x1f
042D84  idiv   ecx
042D86  cmp    dword ptr [0xaeb04], eax
042D8C  jl     0x42d9a
042D8E  cmp    dword ptr [0xbd9c0], esi
042D94  jne    0x42ca8
042D9A  cmp    esi, dword ptr [0xbd9c0]
042DA0  jne    0x42dc1
042DA2  lea    ebx, [ebp - 0x6c]
042DA5  mov    dword ptr [esp], ebx
042DA8  mov    dword ptr [esp + 4], esi
042DAC  mov    eax, dword ptr [esi + 0xc]
042DAF  call   dword ptr [eax + 0x5c]
042DB2  lea    ecx, [ebp - 0x5c]
042DB5  mov    dword ptr [esp], ecx
042DB8  mov    dword ptr [esp + 4], ebx
042DBC  call   0x17d70
042DC1  mov    eax, dword ptr [ebp + 0x18]
042DC4  sub    ecx, ecx
042DC6  mov    eax, dword ptr [eax + 0x30]
042DC9  cmp    ecx, eax
042DCB  jge    0x42f4c
042DD1  mov    ebx, dword ptr [ebp + 0x14]
042DD4  sub    edx, edx
042DD6  cmp    edx, ebx
042DD8  je     0x42f4c
042DDE  mov    dword ptr [ebp - 0x24], ecx
042DE1  mov    dword ptr [ebp - 0x18], 0
042DE8  mov    dword ptr [ebp - 0x1c], 0
042DEF  mov    dword ptr [ebp - 0x14], esi
042DF2  jmp    0x42dff
042DF4  mov    dword ptr [ebp - 0x24], ebx
042DF7  mov    dword ptr [ebp - 0x18], esi
042DFA  mov    ebx, edx
042DFC  mov    dword ptr [ebp - 0x1c], ecx
042DFF  test   ebx, ebx
042E01  je     0x42f28
042E07  mov    eax, dword ptr [ebp + 8]
042E0A  sub    edi, edi
042E0C  add    eax, 4
042E0F  mov    dword ptr [esp], 0xbe294
042E16  mov    dword ptr [esp + 4], eax
042E1A  mov    dword ptr [esp + 8], 1
042E22  mov    dword ptr [esp + 0xc], 0
042E2A  call   0x40d3c
042E2F  mov    esi, eax
042E31  test   esi, esi
042E33  je     0x42ed0
042E39  mov    eax, dword ptr [ebp + 0x18]
042E3C  lea    edi, [ebp - 0x6c]
042E3F  add    eax, 0x24
042E42  mov    dword ptr [ebp - 4], eax
042E45  mov    eax, dword ptr [ebp - 0x14]
042E48  cmp    dword ptr [0xbd9c0], eax
042E4E  je     0x42e56
042E50  inc    dword ptr [0xaeb04]
042E56  mov    eax, dword ptr [ebx + 4]
042E59  mov    dword ptr [ebp - 0x6c], eax
042E5C  mov    eax, dword ptr [ebx + 8]
042E5F  mov    dword ptr [edi + 4], eax
042E62  mov    eax, dword ptr [ebx + 0xc]
042E65  mov    dword ptr [edi + 8], eax
042E68  mov    dword ptr [esp], edi
042E6B  lea    eax, [ebp - 0x5c]
042E6E  mov    dword ptr [esp + 4], eax
042E72  call   0x16428
042E77  mov    dword ptr [esp], esi
042E7A  mov    eax, dword ptr [ebp - 0x14]
042E7D  mov    dword ptr [esp + 4], eax
042E81  mov    dword ptr [esp + 8], edi
042E85  call   0x61aa0
042E8A  lea    eax, [esi + 0x64]
042E8D  mov    dword ptr [esp], eax
042E90  mov    eax, dword ptr [ebp - 0x14]
042E93  mov    dword ptr [esp + 4], eax
042E97  call   0x4116c
042E9C  mov    dword ptr [esp], 0xbcdf8
042EA3  mov    dword ptr [esp + 4], esi
042EA7  call   0x21038
042EAC  mov    eax, dword ptr [ebp - 4]
042EAF  mov    dword ptr [esp], eax
042EB2  mov    dword ptr [esp + 4], esi
042EB6  call   0x4116c
042EBB  mov    eax, dword ptr [esi + 0x14]
042EBE  mov    edi, dword ptr [eax + 0xb0]
042EC4  sub    dword ptr [ebx + 0x18], edi
042EC7  mov    dword ptr [ebp - 0xc], 1
042ECE  jmp    0x42ed9
042ED0  mov    ebx, dword ptr [ebp - 0x18]
042ED3  mov    eax, dword ptr [ebp - 0x1c]
042ED6  mov    dword ptr [ebp - 0xc], eax
042ED9  mov    eax, dword ptr [ebp + 0x18]
042EDC  mov    eax, dword ptr [eax + 0x2c]
042EDF  mov    eax, dword ptr [eax]
042EE1  test   eax, eax
042EE3  je     0x42eec
042EE5  mov    ax, word ptr [eax + 0x76]
042EE9  jmp    0x42eee
042EEC  sub    eax, eax
042EEE  mov    ecx, dword ptr [ebp + 0x18]
042EF1  mov    dword ptr [esp], ecx
042EF4  mov    dword ptr [esp + 4], eax
042EF8  call   0x42804
042EFD  mov    edx, eax
042EFF  mov    eax, dword ptr [ebp - 0x14]
042F02  cmp    eax, dword ptr [0xbd9c0]
042F08  jne    0x42f16
042F0A  cmp    byte ptr [0xbcc63], 0
042F11  je     0x42f16
042F13  add    dword ptr [ebx + 0x18], edi
042F16  mov    eax, dword ptr [ebp + 0x18]
042F19  mov    edi, esi
042F1B  mov    esi, ebx
042F1D  mov    eax, dword ptr [eax + 0x30]
042F20  mov    ecx, dword ptr [ebp - 0xc]
042F23  jmp    0x42f30
042F28  mov    esi, dword ptr [ebp - 0x18]
042F2B  mov    edx, ebx
042F2D  mov    ecx, dword ptr [ebp - 0x1c]
042F30  mov    ebx, dword ptr [ebp - 0x24]
042F33  inc    ebx
042F34  cmp    ebx, eax
042F36  jge    0x42f40
042F38  cmp    esi, edx
042F3A  jne    0x42df4
042F40  mov    esi, dword ptr [ebp - 0x14]
042F43  mov    dword ptr [ebp - 0x20], edi
042F46  mov    dword ptr [ebp - 8], ecx
042F49  jmp    0x42f53
042F4C  mov    dword ptr [ebp - 8], 0
042F53  cmp    byte ptr [ebp - 8], 0
042F57  je     0x42d0b
042F5D  mov    dword ptr [esp], 0xbce10
042F64  sub    edi, edi
042F66  mov    dword ptr [esp + 4], esi
042F6A  mov    eax, dword ptr [ebp - 0x20]
042F6D  mov    dword ptr [esp + 8], eax
042F71  mov    dword ptr [esp + 0xc], 0
042F79  call   0x1a950
042F7E  mov    eax, dword ptr [ebp - 0x20]
042F81  mov    eax, dword ptr [eax + 0x14]
042F84  mov    eax, dword ptr [eax + 0x88]
042F8A  mov    dword ptr [ebp - 0x30], eax
042F8D  cmp    esi, dword ptr [0xbd9c0]
042F93  jne    0x42cf6
042F99  mov    eax, dword ptr [ebp + 8]
042F9C  mov    eax, dword ptr [eax]
042F9E  test   eax, eax
042FA0  je     0x42fa8
042FA2  mov    ax, word ptr [eax + 0x76]
042FA6  jmp    0x42faa
042FA8  sub    eax, eax
042FAA  mov    ecx, dword ptr [0xaf538]
042FB0  cmp    ax, 0x2000
042FB4  je     0x42cac
042FBA  cmp    byte ptr [ecx + 0x278], 0
042FC1  jne    0x42cf6
042FC7  cmp    byte ptr [ecx + 0x210], 0
042FCE  je     0x42cf6
042FD4  cmp    byte ptr [ecx + 0x2ad], 0
042FDB  je     0x42cf6
042FE1  cmp    byte ptr [ecx + 0x20d], 0
042FE8  jne    0x42cf6
042FEE  mov    byte ptr [ecx + 0x278], 2
042FF5  mov    dword ptr [ecx + 0x284], edi
042FFB  mov    eax, dword ptr [0xb0b2c]
043000  mov    byte ptr [ecx + 0x27c], 1
043007  mov    dword ptr [ecx + 0x280], eax
04300D  jmp    0x42cf6
043014  sub    eax, eax
043016  ret    
043018  sub    eax, eax
04301A  ret    
