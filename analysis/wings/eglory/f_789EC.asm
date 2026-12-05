0789EC  push   ebp
0789ED  mov    ebp, esp
0789EF  sub    esp, 0xb8
0789F5  push   edi
0789F6  push   esi
0789F7  push   ebx
0789F8  sub    esp, 0x10
0789FB  cmp    word ptr [0xaeaec], 0
078A03  jne    0x78a0c
078A05  mov    byte ptr [0xbf0e8], 0
078A0C  mov    edi, dword ptr [ebp + 8]
078A0F  lea    ecx, [edi + 8]
078A12  mov    dword ptr [ebp - 0x20], ecx
078A15  mov    dword ptr [esp], ecx
078A18  call   0x1fe3c
078A1D  mov    dword ptr [ebp - 0x2c], eax
078A20  mov    dword ptr [ebp - 0x28], eax
078A23  mov    eax, dword ptr [ebp - 0x28]
078A26  mov    dword ptr [edi + 0x70], eax
078A29  mov    eax, dword ptr [edi]
078A2B  lea    esi, [ebp - 0x4c]
078A2E  mov    dword ptr [esp], eax
078A31  mov    eax, dword ptr [eax + 0xc]
078A34  call   dword ptr [eax + 0x40]
078A37  mov    dword ptr [esp], esi
078A3A  mov    dword ptr [esp + 4], eax
078A3E  call   0x17d30
078A43  mov    dword ptr [esp], esi
078A46  call   0x18bc4
078A4B  mov    dword ptr [ebp - 0x50], eax
078A4E  mov    eax, dword ptr [ebp - 0x50]
078A51  mov    dword ptr [edi + 0xd4], eax
078A57  mov    dword ptr [esp], esi
078A5A  call   0x18bac
078A5F  mov    dword ptr [ebp - 0x54], eax
078A62  mov    eax, dword ptr [ebp - 0x54]
078A65  mov    dword ptr [edi + 0xd8], eax
078A6B  mov    dword ptr [esp], edi
078A6E  mov    eax, dword ptr [edi + 0x28]
078A71  call   dword ptr [eax + 0x54]
078A74  mov    eax, dword ptr [edi]
078A76  mov    ecx, dword ptr [eax + 0x7c]
078A79  mov    dword ptr [ebp - 0x24], ecx
078A7C  cmp    word ptr [0xaeaec], 0
078A84  jne    0x78a8a
078A86  mov    byte ptr [edi + 0x20], 1
078A8A  mov    dword ptr [ebp - 0x58], 0
078A91  cmp    dword ptr [0xbd9c0], eax
078A97  jne    0x78bde
078A9D  mov    edx, dword ptr [0xbfeb4]
078AA3  cmp    dl, 0x23
078AA6  jne    0x78b6c
078AAC  mov    ecx, dword ptr [0xbfeb8]
078AB2  test   cl, 0x30
078AB5  jne    0x78b6c
078ABB  test   cl, 0xc0
078ABE  jne    0x78b6c
078AC4  mov    eax, dword ptr [eax + 0x20]
078AC7  mov    dword ptr [ebp - 0x60], 0x347
078ACE  mov    dword ptr [ebp - 0x5c], eax
078AD1  mov    eax, dword ptr [ebp - 0x5c]
078AD4  mov    dword ptr [esp], eax
078AD7  mov    eax, dword ptr [ebp - 0x60]
078ADA  mov    dword ptr [esp + 4], eax
078ADE  call   0x15dab
078AE3  mov    dword ptr [ebp - 0x68], eax
078AE6  lea    esi, [ebp - 0x84]
078AEC  mov    dword ptr [ebp - 0x64], eax
078AEF  mov    ecx, dword ptr [ebp - 0x64]
078AF2  sar    ecx, 8
078AF5  cmp    byte ptr [edi + 0x20], 0
078AF9  je     0x78b10
078AFB  mov    dword ptr [esp], esi
078AFE  mov    dword ptr [esp + 4], 0xbb3c8
078B06  call   0xa6294
078B0B  jmp    0x78b4f
078B0D  nop    
078B0E  nop    
078B0F  nop    
078B10  cmp    ecx, 0x32
078B13  jge    0x78b28
078B15  mov    dword ptr [esp], esi
078B18  mov    dword ptr [esp + 4], 0xbb3dc
078B20  call   0xa6294
078B25  jmp    0x78b4f
078B27  nop    
078B28  add    ecx, 0x32
078B2B  mov    ebx, 0x64
078B30  mov    dword ptr [esp], esi
078B33  mov    dword ptr [esp + 4], 0xbb3f8
078B3B  mov    eax, ecx
078B3D  mov    edx, eax
078B3F  sar    edx, 0x1f
078B42  idiv   ebx
078B44  sub    ecx, edx
078B46  mov    dword ptr [esp + 8], ecx
078B4A  call   0xa6294
078B4F  mov    dword ptr [ebp - 0x88], 0x200
078B59  mov    dword ptr [esp], 0xbce38
078B60  mov    dword ptr [esp + 4], esi
078B64  mov    eax, dword ptr [ebp - 0x88]
078B6A  jmp    0x78bd3
078B6C  cmp    dl, 0x1f
078B6F  jne    0x78bde
078B71  mov    ecx, dword ptr [0xbfeb8]
078B77  test   cl, 0x30
078B7A  jne    0x78bde
078B7C  test   cl, 0xc0
078B7F  jne    0x78bde
078B81  mov    eax, dword ptr [edi + 0x70]
078B84  mov    dword ptr [ebp - 0x80], eax
078B87  mov    eax, dword ptr [ebp - 0x80]
078B8A  mov    dword ptr [esp], eax
078B8D  mov    eax, dword ptr [0xaeac0]
078B92  mov    dword ptr [esp + 4], eax
078B96  call   0x15dab
078B9B  mov    dword ptr [ebp - 0x80], eax
078B9E  sar    eax, 8
078BA1  lea    esi, [ebp - 0x7c]
078BA4  mov    dword ptr [esp], esi
078BA7  mov    dword ptr [esp + 4], 0xbb410
078BAF  mov    dword ptr [esp + 8], eax
078BB3  call   0xa6294
078BB8  mov    dword ptr [ebp - 0x84], 0x200
078BC2  mov    dword ptr [esp], 0xbce38
078BC9  mov    dword ptr [esp + 4], esi
078BCD  mov    eax, dword ptr [ebp - 0x84]
078BD3  mov    dword ptr [esp + 8], eax
078BD7  call   0x58850
078BDC  mov    eax, dword ptr [edi]
078BDE  mov    dword ptr [ebp - 0x5c], 0x300
078BE5  mov    ecx, dword ptr [ebp - 0x58]
078BE8  mov    dword ptr [ebp - 0x60], ecx
078BEB  cmp    eax, dword ptr [0xbd9c0]
078BF1  jne    0x78cb4
078BF7  mov    ecx, dword ptr [0xaeb24]
078BFD  test   ecx, ecx
078BFF  je     0x78cb4
078C05  mov    edx, dword ptr [ebp - 0x60]
078C08  add    edx, 0x6400
078C0E  mov    dword ptr [ebp - 0x68], edx
078C11  mov    dword ptr [ebp - 0x64], edx
078C14  mov    edx, dword ptr [ebp - 0x64]
078C17  cmp    dword ptr [eax + 0x20], edx
078C1A  setl   dl
078C1D  shl    edx, 0x18
078C20  sar    edx, 0x18
078C23  test   dl, dl
078C25  je     0x78cb4
078C2B  add    eax, 0x18
078C2E  mov    dword ptr [esp], ecx
078C31  mov    dword ptr [esp + 4], eax
078C35  call   0x63528
078C3A  mov    dword ptr [ebp - 0x68], eax
078C3D  test   eax, eax
078C3F  je     0x78cb4
078C41  mov    eax, dword ptr [edi]
078C43  mov    ecx, dword ptr [ebp - 0x68]
078C46  cmp    dword ptr [eax + 0x20], ecx
078C49  setl   cl
078C4C  shl    ecx, 0x18
078C4F  sar    ecx, 0x18
078C52  test   cl, cl
078C54  je     0x78cb4
078C56  mov    byte ptr [edi + 0x20], 0
078C5A  mov    dword ptr [esp], eax
078C5D  mov    dword ptr [esp + 4], 0
078C65  call   0x3eb64
078C6A  mov    ecx, dword ptr [ebp - 0x20]
078C6D  mov    dword ptr [ecx], 0
078C73  mov    dword ptr [edi + 0xc], 0
078C7A  mov    eax, dword ptr [ebp - 0x60]
078C7D  mov    dword ptr [edi + 0x10], eax
078C80  mov    eax, dword ptr [edi]
078C82  mov    ecx, dword ptr [edi + 0x10]
078C85  sub    ecx, dword ptr [eax + 0x20]
078C88  mov    dword ptr [edi + 0x10], ecx
078C8B  cmp    dword ptr [edi + 0x10], 0xffffec00
078C92  setg   al
078C95  shl    eax, 0x18
078C98  sar    eax, 0x18
078C9B  test   al, al
078C9D  je     0x78ca6
078C9F  mov    dword ptr [edi + 0x10], 0xffffec00
078CA6  mov    eax, dword ptr [edi + 0x10]
078CA9  lea    eax, [eax + eax*2]
078CAC  mov    dword ptr [edi + 0x10], eax
078CAF  jmp    0x79a88
078CB4  cmp    byte ptr [edi + 0x20], 0
078CB8  je     0x78d02
078CBA  cmp    word ptr [0xaeaec], 3
078CC2  jbe    0x78d02
078CC4  mov    dword ptr [esp], edi
078CC7  mov    eax, dword ptr [edi + 0x28]
078CCA  call   dword ptr [eax + 0x18]
078CCD  mov    eax, dword ptr [edi]
078CCF  mov    dword ptr [ebp - 0x68], 0x300
078CD6  mov    ecx, dword ptr [ebp - 0x5c]
078CD9  mov    edx, dword ptr [ebp - 0x60]
078CDC  lea    ecx, [edx + ecx + 0x300]
078CE3  mov    dword ptr [ebp - 0x60], ecx
078CE6  cmp    eax, dword ptr [0xbd9c0]
078CEC  jne    0x78d02
078CEE  cmp    dword ptr [eax + 0x20], ecx
078CF1  setg   al
078CF4  shl    eax, 0x18
078CF7  sar    eax, 0x18
078CFA  test   al, al
078CFC  je     0x78d02
078CFE  mov    byte ptr [edi + 0x20], 0
078D02  mov    dword ptr [esp], edi
078D05  call   0x79aa0
078D0A  mov    ebx, dword ptr [ebp + 0xc]
078D0D  cmp    dword ptr [edi + 0xf4], 0
078D14  jge    0x78d20
078D16  mov    dword ptr [edi + 0xf4], 0
078D20  cmp    dword ptr [edi + 0xfc], 0
078D27  jge    0x78d33
078D29  mov    dword ptr [edi + 0xfc], 0
078D33  cmp    byte ptr [edi + 0xdc], 0
078D3A  je     0x78d44
078D3C  mov    eax, dword ptr [edi + 0xec]
078D42  jmp    0x78d47
078D44  mov    al, byte ptr [ebx + 0x3b]
078D47  mov    dword ptr [ebp - 0xc], eax
078D4A  mov    ecx, 0xa
078D4F  movsx  eax, byte ptr [ebp - 0xc]
078D53  shl    eax, 8
078D56  mov    dword ptr [ebp - 0x68], eax
078D59  mov    dword ptr [edi + 0x64], eax
078D5C  mov    eax, dword ptr [edi + 0x64]
078D5F  mov    edx, eax
078D61  sar    edx, 0x1f
078D64  idiv   ecx
078D66  mov    dword ptr [edi + 0x64], eax
078D69  cmp    dword ptr [edi + 0xf4], 0
078D70  sete   al
078D73  shl    eax, 0x18
078D76  sar    eax, 0x18
078D79  test   al, al
078D7B  jne    0x78d91
078D7D  cmp    dword ptr [edi + 0xfc], 0
078D84  sete   al
078D87  shl    eax, 0x18
078D8A  sar    eax, 0x18
078D8D  test   al, al
078D8F  je     0x78db0
078D91  sub    eax, eax
078D93  mov    dword ptr [ebp - 0x6c], eax
078D96  mov    dword ptr [edi + 0x58], eax
078D99  mov    dword ptr [ebp - 0x70], eax
078D9C  mov    dword ptr [edi + 0x64], eax
078D9F  mov    byte ptr [edi + 0x68], 0
078DA3  mov    dword ptr [ebp - 0x14], 0
078DAA  jmp    0x78e8c
078DAF  nop    
078DB0  mov    dword ptr [esp], edi
078DB3  mov    eax, dword ptr [ebp - 0xc]
078DB6  mov    dword ptr [esp + 4], eax
078DBA  call   0x75c2c
078DBF  mov    eax, dword ptr [eax]
078DC1  mov    dword ptr [edi + 0x58], eax
078DC4  mov    eax, dword ptr [edi + 0x58]
078DC7  mov    dword ptr [esp], eax
078DCA  mov    eax, dword ptr [0xbee30]
078DCF  mov    dword ptr [esp + 4], eax
078DD3  call   0x15dab
078DD8  mov    dword ptr [edi + 0x58], eax
078DDB  mov    eax, dword ptr [0xbee14]
078DE0  mov    dword ptr [ebp - 0x6c], eax
078DE3  cmp    dword ptr [ebp - 0x6c], 0
078DE7  je     0x78dfd
078DE9  mov    dword ptr [esp], eax
078DEC  mov    eax, dword ptr [0xaeae0]
078DF1  mov    dword ptr [esp + 4], eax
078DF5  call   0x15dab
078DFA  mov    dword ptr [ebp - 0x6c], eax
078DFD  mov    dword ptr [esp], 0x2fd
078E04  call   0x29be0
078E09  test   eax, eax
078E0B  jne    0x78e18
078E0D  mov    eax, dword ptr [edi + 0x74]
078E10  mov    dword ptr [ebp - 0x70], eax
078E13  jmp    0x78e1f
078E15  nop    
078E16  nop    
078E17  nop    
078E18  mov    dword ptr [ebp - 0x70], 0
078E1F  mov    eax, dword ptr [ebp - 0x70]
078E22  mov    dword ptr [esp], eax
078E25  mov    eax, dword ptr [edi + 0x64]
078E28  mov    dword ptr [esp + 4], eax
078E2C  call   0x15dab
078E31  mov    dword ptr [ebp - 0x70], eax
078E34  mov    dword ptr [esp], eax
078E37  mov    eax, dword ptr [0xaeae0]
078E3C  mov    dword ptr [esp + 4], eax
078E40  call   0x15dab
078E45  add    eax, dword ptr [ebp - 0x6c]
078E48  mov    dword ptr [ebp - 0x70], eax
078E4B  sub    dword ptr [edi + 0xf4], eax
078E51  cmp    dword ptr [edi + 0xf4], 0
078E58  jg     0x78e86
078E5A  mov    eax, dword ptr [0xbd9c0]
078E5F  cmp    dword ptr [edi], eax
078E61  jne    0x78e86
078E63  mov    dword ptr [ebp - 0x74], 0x1e6
078E6A  mov    dword ptr [esp], 0xbce38
078E71  mov    dword ptr [esp + 4], 0xbb424
078E79  mov    dword ptr [esp + 8], 0x1e6
078E81  call   0x58850
078E86  mov    eax, dword ptr [ebp - 0xc]
078E89  mov    dword ptr [ebp - 0x14], eax
078E8C  cmp    dword ptr [edi + 0xfc], 0
078E93  setg   al
078E96  shl    eax, 0x18
078E99  sar    eax, 0x18
078E9C  test   al, al
078E9E  je     0x78ef2
078EA0  mov    ecx, dword ptr [0xbee18]
078EA6  test   ecx, ecx
078EA8  setg   al
078EAB  shl    eax, 0x18
078EAE  sar    eax, 0x18
078EB1  test   al, al
078EB3  je     0x78ef2
078EB5  mov    dword ptr [ebp - 0x6c], ecx
078EB8  mov    dword ptr [esp], ecx
078EBB  mov    eax, dword ptr [0xaeae0]
078EC0  mov    dword ptr [esp + 4], eax
078EC4  call   0x15dab
078EC9  mov    dword ptr [ebp - 0x6c], eax
078ECC  cmp    eax, dword ptr [edi + 0xfc]
078ED2  setg   cl
078ED5  shl    ecx, 0x18
078ED8  sar    ecx, 0x18
078EDB  test   cl, cl
078EDD  je     0x78eec
078EDF  sub    eax, eax
078EE1  mov    dword ptr [ebp - 0x70], eax
078EE4  mov    dword ptr [edi + 0xfc], eax
078EEA  jmp    0x78ef2
078EEC  sub    dword ptr [edi + 0xfc], eax
078EF2  test   byte ptr [edi + 0x104], 1
078EF9  je     0x78f19
078EFB  sub    eax, eax
078EFD  mov    dword ptr [ebp - 0x6c], eax
078F00  mov    dword ptr [edi + 0x58], eax
078F03  mov    eax, dword ptr [0xaeae0]
078F08  mov    byte ptr [edi + 0x68], 0
078F0C  add    dword ptr [edi + 0x10c], eax
078F12  mov    dword ptr [ebp - 0x14], 0
078F19  mov    eax, dword ptr [edi]
078F1B  cmp    eax, dword ptr [0xbd9c0]
078F21  jne    0x79028
078F27  mov    cl, byte ptr [0xafffc]
078F2D  cmp    byte ptr [ebp - 0x14], 0
078F31  jle    0x78fb0
078F33  test   cl, cl
078F35  jne    0x79028
078F3B  mov    ecx, dword ptr [eax + 0x18]
078F3E  lea    esi, [ebp - 0x84]
078F44  mov    dword ptr [ebp - 0x84], ecx
078F4A  mov    ecx, dword ptr [eax + 0x1c]
078F4D  mov    dword ptr [ebp - 0x80], ecx
078F50  mov    ecx, dword ptr [eax + 0x20]
078F53  mov    dword ptr [ebp - 0x7c], ecx
078F56  lea    ecx, [ebp - 0x74]
078F59  mov    dword ptr [esp], ecx
078F5C  mov    dword ptr [esp + 4], eax
078F60  mov    eax, dword ptr [eax + 0xc]
078F63  call   dword ptr [eax + 0x4c]
078F66  lea    eax, [ebp - 0x94]
078F6C  mov    edx, dword ptr [ebp - 0x74]
078F6F  mov    dword ptr [ebp - 0x94], edx
078F75  mov    edx, dword ptr [ebp - 0x70]
078F78  mov    dword ptr [ebp - 0x90], edx
078F7E  mov    edx, dword ptr [ebp - 0x6c]
078F81  mov    dword ptr [ebp - 0x8c], edx
078F87  mov    dword ptr [esp], 0x11
078F8E  mov    dword ptr [esp + 4], esi
078F92  mov    dword ptr [esp + 8], eax
078F96  mov    eax, dword ptr [edi]
078F98  mov    dword ptr [esp + 0xc], eax
078F9C  call   0x675e0
078FA1  mov    byte ptr [0xafffc], 1
078FA8  mov    esi, dword ptr [edi]
078FAA  jmp    0x7902a
078FAF  nop    
078FB0  test   cl, cl
078FB2  je     0x79028
078FB4  mov    ecx, dword ptr [eax + 0x18]
078FB7  lea    esi, [ebp - 0x84]
078FBD  mov    dword ptr [ebp - 0x84], ecx
078FC3  mov    ecx, dword ptr [eax + 0x1c]
078FC6  mov    dword ptr [ebp - 0x80], ecx
078FC9  mov    ecx, dword ptr [eax + 0x20]
078FCC  mov    dword ptr [ebp - 0x7c], ecx
078FCF  lea    ecx, [ebp - 0x74]
078FD2  mov    dword ptr [esp], ecx
078FD5  mov    dword ptr [esp + 4], eax
078FD9  mov    eax, dword ptr [eax + 0xc]
078FDC  call   dword ptr [eax + 0x4c]
078FDF  lea    eax, [ebp - 0x94]
078FE5  mov    edx, dword ptr [ebp - 0x74]
078FE8  mov    dword ptr [ebp - 0x94], edx
078FEE  mov    edx, dword ptr [ebp - 0x70]
078FF1  mov    dword ptr [ebp - 0x90], edx
078FF7  mov    edx, dword ptr [ebp - 0x6c]
078FFA  mov    dword ptr [ebp - 0x8c], edx
079000  mov    dword ptr [esp], 0x12
079007  mov    dword ptr [esp + 4], esi
07900B  mov    dword ptr [esp + 8], eax
07900F  mov    eax, dword ptr [edi]
079011  mov    dword ptr [esp + 0xc], eax
079015  call   0x675e0
07901A  mov    byte ptr [0xafffc], 0
079021  mov    esi, dword ptr [edi]
079023  jmp    0x7902a
079025  nop    
079026  nop    
079027  nop    
079028  mov    esi, eax
07902A  cmp    esi, dword ptr [0xbd9c0]
079030  jne    0x790a5
079032  movsx  ecx, byte ptr [ebp - 0x14]
079036  mov    eax, ecx
079038  shl    eax, 4
07903B  sub    eax, ecx
07903D  imul   eax, dword ptr [0xbee30]
079044  sar    eax, 8
079047  test   eax, eax
079049  jle    0x7904e
07904B  add    eax, 0x32
07904E  shl    eax, 8
079051  mov    ecx, dword ptr [0xaf530]
079057  cmp    ecx, eax
079059  setl   dl
07905C  shl    edx, 0x18
07905F  sar    edx, 0x18
079062  test   dl, dl
079064  je     0x7907c
079066  mov    eax, dword ptr [0xaeae0]
07906B  lea    eax, [eax + eax*4]
07906E  shl    eax, 3
079071  mov    dword ptr [ebp - 0x70], eax
079074  mov    dword ptr [ebp - 0x6c], eax
079077  add    ecx, dword ptr [ebp - 0x6c]
07907A  jmp    0x7909f
07907C  cmp    ecx, eax
07907E  setg   al
079081  shl    eax, 0x18
079084  sar    eax, 0x18
079087  test   al, al
079089  je     0x790a5
07908B  mov    eax, dword ptr [0xaeae0]
079090  lea    eax, [eax + eax*4]
079093  shl    eax, 3
079096  mov    dword ptr [ebp - 0x74], eax
079099  mov    dword ptr [ebp - 0x70], eax
07909C  sub    ecx, dword ptr [ebp - 0x70]
07909F  mov    dword ptr [0xaf530], ecx
0790A5  cmp    dword ptr [edi + 0xfc], 0
0790AC  sete   al
0790AF  shl    eax, 0x18
0790B2  sar    eax, 0x18
0790B5  test   al, al
0790B7  je     0x7924c
0790BD  mov    dword ptr [esp], edi
0790C0  call   0x75ddc
0790C5  mov    ecx, dword ptr [edi]
0790C7  test   al, al
0790C9  jne    0x7924e
0790CF  cmp    byte ptr [ecx + 0x6d], 0
0790D3  jne    0x7924e
0790D9  mov    al, byte ptr [ebx + 0x3b]
0790DC  test   al, al
0790DE  jle    0x790f0
0790E0  shl    eax, 0x18
0790E3  sar    eax, 0x18
0790E6  shl    eax, 8
0790E9  mov    dword ptr [ebp - 0x6c], eax
0790EC  jmp    0x790f7
0790EE  nop    
0790EF  nop    
0790F0  mov    dword ptr [ebp - 0x6c], 0xffffff00
0790F7  mov    eax, dword ptr [ebp - 0x6c]
0790FA  mov    dword ptr [esp], eax
0790FD  mov    eax, dword ptr [0xaeae0]
079102  mov    dword ptr [esp + 4], eax
079106  call   0x15dab
07910B  mov    dword ptr [ebp - 0x6c], eax
07910E  add    dword ptr [edi + 0xd0], eax
079114  cmp    dword ptr [edi + 0xd0], 0x4b00
07911E  setg   al
079121  shl    eax, 0x18
079124  sar    eax, 0x18
079127  test   al, al
079129  je     0x7915f
07912B  mov    eax, dword ptr [0xbd9c0]
079130  cmp    dword ptr [edi], eax
079132  jne    0x7915f
079134  cmp    byte ptr [0xaf52a], 0
07913B  jne    0x7915f
07913D  mov    dword ptr [ebp - 0x70], 0x200
079144  mov    dword ptr [esp], 0xbce38
07914B  mov    dword ptr [esp + 4], 0xbb430
079153  mov    eax, dword ptr [ebp - 0x70]
079156  mov    dword ptr [esp + 8], eax
07915A  call   0x58850
07915F  cmp    dword ptr [edi + 0xd0], 0x6400
079169  setg   al
07916C  shl    eax, 0x18
07916F  sar    eax, 0x18
079172  test   al, al
079174  je     0x79201
07917A  mov    dword ptr [esp], 4
079181  call   0x15c8c
079186  cmp    eax, 1
079189  jne    0x79201
07918B  mov    eax, dword ptr [edi]
07918D  mov    dword ptr [esp], eax
079190  call   0x3aef4
079195  mov    eax, dword ptr [0xbd9c0]
07919A  cmp    dword ptr [edi], eax
07919C  jne    0x791cc
07919E  mov    dword ptr [esp], 5
0791A5  call   0x6769c
0791AA  mov    dword ptr [ebp - 0x74], 0x200
0791B1  mov    dword ptr [esp], 0xbce38
0791B8  mov    dword ptr [esp + 4], 0xbb444
0791C0  mov    eax, dword ptr [ebp - 0x74]
0791C3  mov    dword ptr [esp + 8], eax
0791C7  call   0x58850
0791CC  mov    ecx, dword ptr [ebp - 0x24]
0791CF  mov    dword ptr [esp], ecx
0791D2  mov    dword ptr [esp + 4], 0xaffd0
0791DA  call   0x3da0c
0791DF  test   eax, eax
0791E1  je     0x79201
0791E3  mov    cl, byte ptr [eax]
0791E5  mov    dl, byte ptr [eax + 1]
0791E8  and    ecx, 0xff
0791EE  and    edx, 0xff
0791F4  mov    esi, ecx
0791F6  sub    esi, edx
0791F8  cmp    esi, ecx
0791FA  jl     0x791fe
0791FC  add    cl, dl
0791FE  mov    byte ptr [eax + 1], cl
079201  cmp    dword ptr [edi + 0xd0], 0
079208  setl   al
07920B  shl    eax, 0x18
07920E  sar    eax, 0x18
079211  test   al, al
079213  je     0x79220
079215  sub    eax, eax
079217  mov    dword ptr [ebp - 0x74], eax
07921A  mov    dword ptr [edi + 0xd0], eax
079220  cmp    dword ptr [edi + 0xd0], 0x9600
07922A  setg   al
07922D  shl    eax, 0x18
079230  sar    eax, 0x18
079233  test   al, al
079235  je     0x79245
079237  mov    eax, 0x9600
07923C  mov    dword ptr [ebp - 0x78], eax
07923F  mov    dword ptr [edi + 0xd0], eax
079245  mov    ecx, dword ptr [edi]
079247  jmp    0x7924e
079249  nop    
07924A  nop    
07924B  nop    
07924C  mov    ecx, esi
07924E  cmp    byte ptr [ecx + 0x6d], 0
079252  je     0x7935e
079258  sub    esi, esi
07925A  mov    dword ptr [esp], 0x14
079261  call   0x15c8c
079266  test   eax, eax
079268  jne    0x793a0
07926E  mov    eax, dword ptr [ebp - 0x24]
079271  mov    dword ptr [esp], eax
079274  mov    dword ptr [esp + 4], 0xaffb8
07927C  jmp    0x792ae
07927E  nop    
07927F  nop    
079280  mov    ecx, dword ptr [ebp - 0x24]
079283  mov    dword ptr [esp], ecx
079286  mov    dword ptr [esp + 4], 0xaffc0
07928E  jmp    0x792ae
079290  mov    eax, dword ptr [ebp - 0x24]
079293  mov    dword ptr [esp], eax
079296  mov    dword ptr [esp + 4], 0xaffc8
07929E  jmp    0x792ae
0792A0  mov    ecx, dword ptr [ebp - 0x24]
0792A3  mov    dword ptr [esp], ecx
0792A6  mov    dword ptr [esp + 4], 0xaffa0
0792AE  call   0x3da0c
0792B3  mov    esi, eax
0792B5  test   esi, esi
0792B7  je     0x7935e
0792BD  mov    al, byte ptr [esi]
0792BF  mov    ecx, 0x1900
0792C4  mov    dword ptr [ebp - 0x70], ecx
0792C7  mov    dword ptr [ebp - 0x6c], ecx
0792CA  mov    ecx, dword ptr [ebp - 0x6c]
0792CD  sub    ecx, dword ptr [0xaeae4]
0792D3  and    eax, 0xff
0792D8  imul   ecx, eax
0792DB  mov    eax, 0x1500
0792E0  mov    dword ptr [ebp - 0x80], eax
0792E3  mov    dword ptr [ebp - 0x6c], ecx
0792E6  mov    dword ptr [ebp - 0x74], 0x1900
0792ED  mov    dword ptr [ebp - 0x78], 0x400
0792F4  mov    dword ptr [ebp - 0x7c], eax
0792F7  mov    dword ptr [esp], ecx
0792FA  mov    eax, dword ptr [ebp - 0x7c]
0792FD  mov    dword ptr [esp + 4], eax
079301  call   0x15d98
079306  sar    eax, 3
079309  mov    dword ptr [ebp - 0x6c], eax
07930C  cmp    eax, 0x100
079311  setl   al
079314  shl    eax, 0x18
079317  sar    eax, 0x18
07931A  test   al, al
07931C  je     0x79329
07931E  mov    eax, 0x100
079323  mov    dword ptr [ebp - 0x80], eax
079326  mov    dword ptr [ebp - 0x6c], eax
079329  mov    eax, dword ptr [ebp - 0x6c]
07932C  sar    eax, 8
07932F  xor    ecx, ecx
079331  mov    dword ptr [ebp - 0x1c], eax
079334  mov    al, byte ptr [esi]
079336  mov    cl, al
079338  mov    dword ptr [ebp - 0x18], eax
07933B  xor    eax, eax
07933D  mov    dl, byte ptr [esi + 1]
079340  mov    al, dl
079342  sub    ecx, eax
079344  xor    eax, eax
079346  mov    al, byte ptr [ebp - 0x1c]
079349  cmp    ecx, eax
07934B  jge    0x79358
07934D  mov    eax, dword ptr [ebp - 0x18]
079350  mov    byte ptr [esi + 1], al
079353  jmp    0x7935e
079355  nop    
079356  nop    
079357  nop    
079358  add    dl, byte ptr [ebp - 0x1c]
07935B  mov    byte ptr [esi + 1], dl
07935E  cmp    word ptr [0xaeaec], 0
079366  jne    0x79372
079368  cmp    dword ptr [edi + 0x70], 0
07936C  je     0x79372
07936E  mov    byte ptr [ebx + 0x3b], 0xa
079372  cmp    byte ptr [edi + 0xcc], 0xff
079379  je     0x793c0
07937B  test   byte ptr [edi + 0x104], 4
079382  jne    0x793c0
079384  cmp    byte ptr [edi + 0xdc], 0
07938B  jne    0x793c0
07938D  mov    dword ptr [esp], edi
079390  mov    dword ptr [esp + 4], ebx
079394  call   0x77f94
079399  jmp    0x79a88
07939E  nop    
07939F  nop    
0793A0  cmp    eax, 1
0793A3  je     0x79280
0793A9  cmp    eax, 2
0793AC  je     0x79290
0793B2  cmp    eax, 3
0793B5  je     0x792a0
0793BB  jmp    0x792b5
0793C0  lea    esi, [edi + 0x14]
0793C3  mov    dword ptr [esp], edi
0793C6  call   0x764c0
0793CB  mov    ecx, dword ptr [eax]
0793CD  mov    dword ptr [esi], ecx
0793CF  mov    ecx, dword ptr [eax + 4]
0793D2  mov    dword ptr [esi + 4], ecx
0793D5  mov    eax, dword ptr [eax + 8]
0793D8  mov    dword ptr [esi + 8], eax
0793DB  mov    dword ptr [esp], edi
0793DE  mov    dword ptr [esp + 4], ebx
0793E2  call   0x76c54
0793E7  mov    dword ptr [esp], edi
0793EA  mov    dword ptr [esp + 4], eax
0793EE  call   0x75d04
0793F3  cmp    byte ptr [edi + 0x20], 0
0793F7  je     0x79588
0793FD  mov    eax, dword ptr [ebx + 0x44]
079400  shl    eax, 8
079403  mov    dword ptr [ebp - 0x6c], eax
079406  cmp    dword ptr [ebp - 0x6c], 0
07940A  jne    0x79418
07940C  mov    eax, dword ptr [ebx + 0x40]
07940F  shl    eax, 8
079412  mov    dword ptr [ebp - 0x70], eax
079415  mov    dword ptr [ebp - 0x6c], eax
079418  mov    ecx, dword ptr [ebp - 0x6c]
07941B  mov    eax, ecx
07941D  sar    eax, 3
079420  shr    eax, 0x1c
079423  add    eax, ecx
079425  sar    eax, 4
079428  mov    dword ptr [ebp - 0x6c], eax
07942B  mov    dword ptr [esp], eax
07942E  mov    eax, dword ptr [edi + 0x70]
079431  mov    dword ptr [esp + 4], eax
079435  call   0x15dab
07943A  mov    dword ptr [ebp - 0x6c], eax
07943D  mov    eax, dword ptr [ebp - 0x6c]
079440  sar    eax, 2
079443  neg    eax
079445  mov    dword ptr [ebp - 0x6c], eax
079448  mov    eax, dword ptr [ebp - 0x6c]
07944B  mov    dword ptr [edi + 0x34], eax
07944E  mov    eax, dword ptr [edi + 0xb8]
079454  cmp    dword ptr [edi + 0x70], eax
079457  jge    0x79588
07945D  mov    eax, dword ptr [edi + 0xb4]
079463  mov    dword ptr [ebp - 0x70], eax
079466  mov    eax, dword ptr [ebp - 0x70]
079469  lea    edx, [ebp - 0x70]
07946C  sub    eax, dword ptr [edi + 0xd8]
079472  sub    ecx, ecx
079474  mov    dword ptr [ebp - 0x70], eax
079477  mov    dword ptr [ebp - 0x74], 0x100
07947E  mov    dword ptr [ebp - 0x78], ecx
079481  mov    dword ptr [edi + 0x2c], ecx
079484  test   eax, eax
079486  setg   cl
079489  shl    ecx, 0x18
07948C  sar    ecx, 0x18
07948F  test   cl, cl
079491  je     0x7950c
079493  cmp    eax, 0x100
079498  setl   al
07949B  shl    eax, 0x18
07949E  mov    ecx, dword ptr [edi]
0794A0  sar    eax, 0x18
0794A3  test   al, al
0794A5  je     0x794d8
0794A7  lea    eax, [ebp - 0x80]
0794AA  lea    ebx, [ebp - 0x7c]
0794AD  mov    dword ptr [ebp - 0x7c], 0
0794B4  mov    dword ptr [ebp - 0x80], 0
0794BB  mov    dword ptr [esp], ecx
0794BE  mov    dword ptr [esp + 4], edx
0794C2  mov    dword ptr [esp + 8], ebx
0794C6  mov    dword ptr [esp + 0xc], eax
0794CA  mov    eax, dword ptr [ecx + 0xc]
0794CD  call   dword ptr [eax + 0x30]
0794D0  jmp    0x79588
0794D5  nop    
0794D6  nop    
0794D7  nop    
0794D8  lea    ebx, [ebp - 0x7c]
0794DB  lea    edx, [ebp - 0x80]
0794DE  mov    dword ptr [ebp - 0x7c], 0
0794E5  mov    dword ptr [ebp - 0x80], 0
0794EC  mov    dword ptr [esp], ecx
0794EF  lea    eax, [ebp - 0x74]
0794F2  mov    dword ptr [esp + 4], eax
0794F6  mov    dword ptr [esp + 8], ebx
0794FA  mov    dword ptr [esp + 0xc], edx
0794FE  mov    eax, dword ptr [ecx + 0xc]
079501  call   dword ptr [eax + 0x30]
079504  jmp    0x79588
079509  nop    
07950A  nop    
07950B  nop    
07950C  test   eax, eax
07950E  setl   cl
079511  shl    ecx, 0x18
079514  sar    ecx, 0x18
079517  test   cl, cl
079519  je     0x79588
07951B  neg    dword ptr [ebp - 0x74]
07951E  cmp    eax, dword ptr [ebp - 0x74]
079521  mov    ecx, dword ptr [edi]
079523  setg   al
079526  shl    eax, 0x18
079529  sar    eax, 0x18
07952C  test   al, al
07952E  je     0x7955c
079530  lea    eax, [ebp - 0x80]
079533  lea    ebx, [ebp - 0x7c]
079536  mov    dword ptr [ebp - 0x7c], 0
07953D  mov    dword ptr [ebp - 0x80], 0
079544  mov    dword ptr [esp], ecx
079547  mov    dword ptr [esp + 4], edx
07954B  mov    dword ptr [esp + 8], ebx
07954F  mov    dword ptr [esp + 0xc], eax
079553  mov    eax, dword ptr [ecx + 0xc]
079556  call   dword ptr [eax + 0x30]
079559  jmp    0x79588
07955B  nop    
07955C  lea    ebx, [ebp - 0x7c]
07955F  lea    edx, [ebp - 0x80]
079562  mov    dword ptr [ebp - 0x7c], 0
079569  mov    dword ptr [ebp - 0x80], 0
079570  mov    dword ptr [esp], ecx
079573  lea    eax, [ebp - 0x74]
079576  mov    dword ptr [esp + 4], eax
07957A  mov    dword ptr [esp + 8], ebx
07957E  mov    dword ptr [esp + 0xc], edx
079582  mov    eax, dword ptr [ecx + 0xc]
079585  call   dword ptr [eax + 0x30]
079588  mov    dword ptr [esp], edi
07958B  mov    dword ptr [esp + 4], esi
07958F  call   0x74ed4
079594  xor    ecx, ecx
079596  mov    cl, byte ptr [edi + 0xa6]
07959C  shl    ecx, 8
07959F  mov    dword ptr [ebp - 0x6c], ecx
0795A2  mov    dword ptr [ebp - 0x70], 0xffffff34
0795A9  mov    eax, dword ptr [ebp - 0x70]
0795AC  mov    dword ptr [esp], eax
0795AF  mov    dword ptr [esp + 4], ecx
0795B3  call   0x15dab
0795B8  mov    dword ptr [ebp - 0x70], eax
0795BB  mov    dl, byte ptr [edi + 0x104]
0795C1  cmp    byte ptr [0xbcc68], 0
0795C8  je     0x7980c
0795CE  mov    ecx, dword ptr [0xbd9c0]
0795D4  cmp    dword ptr [edi], ecx
0795D6  jne    0x7980c
0795DC  test   dl, 0x10
0795DF  jne    0x7980c
0795E5  mov    ecx, dword ptr [edi + 0xb0]
0795EB  cmp    dword ptr [edi + 0x70], ecx
0795EE  setg   cl
0795F1  shl    ecx, 0x18
0795F4  sar    ecx, 0x18
0795F7  test   cl, cl
0795F9  jne    0x79628
0795FB  mov    ecx, dword ptr [ebp - 0x6c]
0795FE  cmp    dword ptr [edi + 0x114], ecx
079604  setg   cl
079607  shl    ecx, 0x18
07960A  sar    ecx, 0x18
07960D  test   cl, cl
07960F  jne    0x79628
079611  cmp    dword ptr [edi + 0x114], eax
079617  setl   al
07961A  shl    eax, 0x18
07961D  sar    eax, 0x18
079620  test   al, al
079622  je     0x798d1
079628  sub    esi, esi
07962A  mov    dword ptr [ebp - 0x10], 0
079631  mov    ebx, dword ptr [ebp - 0x24]
079634  jmp    0x7963b
079636  nop    
079637  nop    
079638  mov    dword ptr [ebp - 0x10], eax
07963B  mov    eax, dword ptr [ebp - 0x10]
07963E  cmp    al, 5
079640  ja     0x796ce
079646  xor    eax, eax
079648  mov    al, byte ptr [ebp - 0x10]
07964B  jmp    dword ptr cs:[eax*4 + 0x79654]
079653  nop    
079654  insb   byte ptr es:[edi], dx
079655  xchg   esi, eax
079656  pop    es
079657  add    byte ptr [esi + edx*4 + 7], bh
07965B  add    byte ptr [esi + edx*4 - 0x6963fff9], cl
079662  pop    es
079663  add    byte ptr [esi + edx*4 - 0x6943fff9], ch
07966A  pop    es
07966B  add    byte ptr [ecx + 0x44c7241c], cl
079671  and    al, 4
079673  mov    eax, 0xeb000aff
079678  dec    esi
079679  nop    
07967A  nop    
07967B  nop    
07967C  mov    dword ptr [esp], ebx
07967F  mov    dword ptr [esp + 4], 0xaffc0
079687  jmp    0x796c7
079689  nop    
07968A  nop    
07968B  nop    
07968C  mov    dword ptr [esp], ebx
07968F  mov    dword ptr [esp + 4], 0xaffc8
079697  jmp    0x796c7
079699  nop    
07969A  nop    
07969B  nop    
07969C  mov    dword ptr [esp], ebx
07969F  mov    dword ptr [esp + 4], 0xaffa0
0796A7  jmp    0x796c7
0796A9  nop    
0796AA  nop    
0796AB  nop    
0796AC  mov    dword ptr [esp], ebx
0796AF  mov    dword ptr [esp + 4], 0xaff98
0796B7  jmp    0x796c7
0796B9  nop    
0796BA  nop    
0796BB  nop    
0796BC  mov    dword ptr [esp], ebx
0796BF  mov    dword ptr [esp + 4], 0xaffb0
0796C7  call   0x3da0c
0796CC  mov    esi, eax
0796CE  test   esi, esi
0796D0  je     0x79739
0796D2  xor    eax, eax
0796D4  mov    al, byte ptr [esi]
0796D6  shl    eax, 8
0796D9  mov    dword ptr [ebp - 0x74], eax
0796DC  mov    dword ptr [ebp - 0x78], 0xe6
0796E3  mov    dword ptr [esp], eax
0796E6  mov    eax, dword ptr [ebp - 0x78]
0796E9  mov    dword ptr [esp + 4], eax
0796ED  call   0x15dab
0796F2  mov    dword ptr [ebp - 0x74], eax
0796F5  cmp    dword ptr [ebp - 0x74], 0x100
0796FC  jge    0x79705
0796FE  mov    dword ptr [ebp - 0x74], 0x100
079705  mov    eax, dword ptr [ebp - 0x74]
079708  sar    eax, 8
07970B  xor    ecx, ecx
07970D  mov    dword ptr [ebp - 8], eax
079710  mov    al, byte ptr [esi + 1]
079713  mov    dl, byte ptr [esi]
079715  mov    dword ptr [ebp - 4], eax
079718  and    eax, 0xff
07971D  mov    cl, dl
07971F  sub    ecx, eax
079721  xor    eax, eax
079723  mov    al, byte ptr [ebp - 8]
079726  cmp    ecx, eax
079728  jge    0x79730
07972A  mov    byte ptr [esi + 1], dl
07972D  jmp    0x79739
07972F  nop    
079730  mov    al, byte ptr [ebp - 4]
079733  add    al, byte ptr [ebp - 8]
079736  mov    byte ptr [esi + 1], al
079739  mov    al, byte ptr [ebp - 0x10]
07973C  inc    eax
07973D  cmp    al, 6
07973F  jb     0x79638
079745  mov    eax, dword ptr [edi]
079747  lea    esi, [ebp - 0x8c]
07974D  mov    ecx, dword ptr [eax + 0x18]
079750  mov    dword ptr [ebp - 0x8c], ecx
079756  mov    ecx, dword ptr [eax + 0x1c]
079759  mov    dword ptr [ebp - 0x88], ecx
07975F  mov    ecx, dword ptr [eax + 0x20]
079762  mov    dword ptr [ebp - 0x84], ecx
079768  lea    ecx, [ebp - 0x7c]
07976B  mov    dword ptr [esp], ecx
07976E  mov    dword ptr [esp + 4], eax
079772  mov    eax, dword ptr [eax + 0xc]
079775  call   dword ptr [eax + 0x4c]
079778  lea    eax, [ebp - 0x9c]
07977E  mov    edx, dword ptr [ebp - 0x7c]
079781  mov    dword ptr [ebp - 0x9c], edx
079787  mov    edx, dword ptr [ebp - 0x78]
07978A  mov    dword ptr [ebp - 0x98], edx
079790  mov    edx, dword ptr [ebp - 0x74]
079793  mov    dword ptr [ebp - 0x94], edx
079799  mov    dword ptr [esp], 0xb
0797A0  mov    dword ptr [esp + 4], esi
0797A4  mov    dword ptr [esp + 8], eax
0797A8  mov    eax, dword ptr [edi]
0797AA  mov    dword ptr [esp + 0xc], eax
0797AE  call   0x675e0
0797B3  mov    dword ptr [esp], 5
0797BA  call   0x6769c
0797BF  or     byte ptr [edi + 0x104], 0x10
0797C6  mov    dword ptr [ebp - 0xa0], 0x500
0797D0  mov    dword ptr [esp], 0xbce38
0797D7  mov    dword ptr [esp + 4], 0xbb454
0797DF  mov    eax, dword ptr [ebp - 0xa0]
0797E5  mov    dword ptr [esp + 8], eax
0797E9  call   0x58850
0797EE  mov    byte ptr [0xaf534], 3
0797F5  mov    eax, dword ptr [edi]
0797F7  mov    dword ptr [esp], eax
0797FA  mov    dword ptr [esp + 4], 0
079802  call   0x3eb64
079807  jmp    0x798d1
07980C  test   dl, 4
07980F  jne    0x79854
079811  test   dl, 0x10
079814  jne    0x79854
079816  mov    eax, dword ptr [edi + 0xb0]
07981C  cmp    dword ptr [edi + 0x70], eax
07981F  setg   al
079822  shl    eax, 0x18
079825  sar    eax, 0x18
079828  test   al, al
07982A  je     0x798d1
079830  mov    ecx, dword ptr [ebp - 0x20]
079833  mov    dword ptr [esp], ecx
079836  call   0x16efc
07983B  mov    eax, dword ptr [edi + 0xb0]
079841  mov    ecx, dword ptr [ebp - 0x20]
079844  mov    dword ptr [ebp - 0x74], eax
079847  mov    eax, dword ptr [ecx]
079849  mov    dword ptr [esp], eax
07984C  mov    esi, dword ptr [ebp - 0x74]
07984F  jmp    0x79899
079851  nop    
079852  nop    
079853  nop    
079854  mov    eax, dword ptr [edi + 0xb0]
07985A  shl    eax, 1
07985C  mov    dword ptr [ebp - 0x78], eax
07985F  mov    dword ptr [ebp - 0x74], eax
079862  mov    eax, dword ptr [ebp - 0x74]
079865  cmp    dword ptr [edi + 0x70], eax
079868  setg   al
07986B  shl    eax, 0x18
07986E  sar    eax, 0x18
079871  test   al, al
079873  je     0x798d1
079875  mov    ecx, dword ptr [ebp - 0x20]
079878  mov    dword ptr [esp], ecx
07987B  call   0x16efc
079880  mov    eax, dword ptr [edi + 0xb0]
079886  mov    ecx, dword ptr [ebp - 0x20]
079889  shl    eax, 1
07988B  mov    dword ptr [ebp - 0x7c], eax
07988E  mov    dword ptr [ebp - 0x80], eax
079891  mov    eax, dword ptr [ecx]
079893  mov    dword ptr [esp], eax
079896  mov    esi, dword ptr [ebp - 0x7c]
079899  mov    dword ptr [esp + 4], esi
07989D  call   0x15dab
0798A2  mov    ecx, dword ptr [ebp - 0x20]
0798A5  mov    dword ptr [ecx], eax
0798A7  mov    eax, dword ptr [ecx + 4]
0798AA  mov    dword ptr [esp], eax
0798AD  mov    dword ptr [esp + 4], esi
0798B1  call   0x15dab
0798B6  mov    ecx, dword ptr [ebp - 0x20]
0798B9  mov    dword ptr [ecx + 4], eax
0798BC  mov    eax, dword ptr [ecx + 8]
0798BF  mov    dword ptr [esp], eax
0798C2  mov    dword ptr [esp + 4], esi
0798C6  call   0x15dab
0798CB  mov    ecx, dword ptr [ebp - 0x20]
0798CE  mov    dword ptr [ecx + 8], eax
0798D1  cmp    byte ptr [edi + 0x20], 0
0798D5  je     0x79a88
0798DB  mov    ecx, dword ptr [ebp - 0x20]
0798DE  lea    esi, [ebp - 0x7c]
0798E1  mov    eax, dword ptr [ecx]
0798E3  mov    dword ptr [ebp - 0x7c], eax
0798E6  mov    eax, dword ptr [ecx + 4]
0798E9  mov    dword ptr [ebp - 0x78], eax
0798EC  mov    eax, dword ptr [ecx + 8]
0798EF  mov    dword ptr [ebp - 0x74], eax
0798F2  lea    eax, [ebp - 0x8c]
0798F8  mov    dword ptr [esp], eax
0798FB  mov    dword ptr [esp + 4], esi
0798FF  lea    eax, [ebp - 0x4c]
079902  mov    dword ptr [esp + 8], eax
079906  call   0x1675c
07990B  mov    eax, dword ptr [ebp - 0x7c]
07990E  sub    eax, dword ptr [ebp - 0x8c]
079914  mov    dword ptr [ebp - 0x7c], eax
079917  mov    eax, dword ptr [ebp - 0x78]
07991A  sub    eax, dword ptr [ebp - 0x88]
079920  mov    dword ptr [ebp - 0x78], eax
079923  mov    eax, dword ptr [ebp - 0x74]
079926  sub    eax, dword ptr [ebp - 0x84]
07992C  mov    dword ptr [ebp - 0x74], eax
07992F  mov    eax, dword ptr [ebp - 0x58]
079932  mov    ecx, dword ptr [edi]
079934  mov    dword ptr [ebp - 0x90], 0x300
07993E  add    eax, 0x300
079943  mov    dword ptr [ebp - 0x98], eax
079949  mov    dword ptr [ebp - 0x94], eax
07994F  mov    eax, dword ptr [ebp - 0x94]
079955  cmp    dword ptr [ecx + 0x20], eax
079958  setle  al
07995B  shl    eax, 0x18
07995E  sar    eax, 0x18
079961  test   al, al
079963  je     0x79972
079965  cmp    dword ptr [ebp - 0x74], 0
079969  jge    0x79972
07996B  mov    dword ptr [ebp - 0x74], 0
079972  mov    dword ptr [esp], esi
079975  call   0x1fe3c
07997A  mov    dword ptr [ebp - 0x9c], eax
079980  cmp    eax, 5
079983  jge    0x79990
079985  sub    eax, eax
079987  mov    dword ptr [ebp - 0x74], eax
07998A  mov    dword ptr [ebp - 0x78], eax
07998D  mov    dword ptr [ebp - 0x7c], eax
079990  mov    ecx, dword ptr [ebp - 0x20]
079993  mov    eax, dword ptr [ebp - 0x7c]
079996  mov    dword ptr [ecx], eax
079998  mov    eax, dword ptr [ebp - 0x78]
07999B  mov    dword ptr [ecx + 4], eax
07999E  mov    eax, dword ptr [ebp - 0x74]
0799A1  mov    dword ptr [ecx + 8], eax
0799A4  mov    dword ptr [esp], ecx
0799A7  call   0x1fe3c
0799AC  mov    dword ptr [ebp - 0xa0], eax
0799B2  mov    dword ptr [ebp - 0x9c], eax
0799B8  mov    eax, dword ptr [ebp - 0x9c]
0799BE  mov    dword ptr [edi + 0x70], eax
0799C1  mov    eax, dword ptr [edi + 0xd8]
0799C7  mov    dword ptr [ebp - 0xa0], eax
0799CD  cmp    dword ptr [edi + 0x70], 0
0799D1  je     0x799e1
0799D3  cmp    word ptr [0xaeaec], 0
0799DB  jne    0x79a88
0799E1  sub    eax, eax
0799E3  mov    dword ptr [ebp - 0xa4], eax
0799E9  mov    dword ptr [edi + 0x2c], eax
0799EC  mov    eax, dword ptr [edi + 0xb4]
0799F2  lea    ecx, [eax - 0x80]
0799F5  mov    dword ptr [ebp - 0xa8], ecx
0799FB  lea    ecx, [eax + 0x80]
079A01  mov    dword ptr [ebp - 0xac], ecx
079A07  mov    ecx, dword ptr [ebp - 0xa0]
079A0D  cmp    ecx, dword ptr [ebp - 0xac]
079A13  setg   dl
079A16  shl    edx, 0x18
079A19  sar    edx, 0x18
079A1C  test   dl, dl
079A1E  jne    0x79a33
079A20  cmp    ecx, dword ptr [ebp - 0xa8]
079A26  setl   cl
079A29  shl    ecx, 0x18
079A2C  sar    ecx, 0x18
079A2F  test   cl, cl
079A31  je     0x79a88
079A33  mov    dword ptr [ebp - 0xb0], eax
079A39  mov    ecx, dword ptr [ebp - 0xb0]
079A3F  lea    eax, [ebp - 0xb0]
079A45  sub    ecx, dword ptr [ebp - 0xa0]
079A4B  mov    dword ptr [ebp - 0xb0], ecx
079A51  mov    esi, dword ptr [edi]
079A53  lea    ecx, [ebp - 0xb4]
079A59  mov    dword ptr [ebp - 0xb4], 0
079A63  lea    edx, [ebp - 0xb8]
079A69  mov    dword ptr [ebp - 0xb8], 0
079A73  mov    dword ptr [esp], esi
079A76  mov    dword ptr [esp + 4], eax
079A7A  mov    dword ptr [esp + 8], ecx
079A7E  mov    dword ptr [esp + 0xc], edx
079A82  mov    eax, dword ptr [esi + 0xc]
079A85  call   dword ptr [eax + 0x30]
079A88  mov    al, 1
079A8A  mov    ebx, dword ptr [ebp - 0xc4]
079A90  mov    esi, dword ptr [ebp - 0xc0]
079A96  mov    edi, dword ptr [ebp - 0xbc]
079A9C  mov    esp, ebp
079A9E  pop    ebp
079A9F  ret    
079AA0  mov    byte ptr [0xaff28], 0
079AA7  mov    byte ptr [0xaff31], 0
079AAE  mov    byte ptr [0xaff30], 0
079AB5  mov    byte ptr [0xaff64], 0
079ABC  mov    byte ptr [0xaff32], 0
079AC3  mov    byte ptr [0xaff38], 0
079ACA  mov    byte ptr [0xaff39], 0
079AD1  mov    byte ptr [0xaff3a], 0
079AD8  mov    byte ptr [0xaff4c], 0
079ADF  mov    byte ptr [0xaff74], 0
079AE6  ret    
