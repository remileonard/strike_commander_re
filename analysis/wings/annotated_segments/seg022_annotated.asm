seg022		segment	para public 'CODE' use16
		assume cs:seg022
		assume es:nothing, ss:nothing, ds:dseg, fs:nothing, gs:nothing
		db 5Fh, 5Eh, 0C9h, 0CBh

; ----------------------------------------------------------------------

; Attributes: bp-based frame

sub_D174		proc far

arg_0		= word ptr  6

		push	bp
		mov	bp, sp
		mov	ax, [bp+arg_0]
		pop	bp
		retf
sub_D174		endp

; ----------------------------------------------------------------------

; Attributes: bp-based frame

; ==============================================================================================
; far : efface les variables 760 à 764 ; commande EFCT 25.
; ==============================================================================================
Gameflow_ClearFlags760_764_D17C		proc far

arg_0		= word ptr  6

		push	bp
		mov	bp, sp
		mov	ax, [bp+arg_0]
		push	2F8h
		call	GameVar_Clear_A4F0
		pop	cx
		push	2FAh
		call	GameVar_Clear_A4F0
		pop	cx
		push	2F9h
		call	GameVar_Clear_A4F0
		pop	cx
		push	2FCh
		call	GameVar_Clear_A4F0
		pop	cx
		push	2FBh
		call	GameVar_Clear_A4F0
		pop	cx
		pop	bp
		retf
Gameflow_ClearFlags760_764_D17C		endp

; ----------------------------------------------------------------------

; Attributes: bp-based frame

; ==============================================================================================
; far : efface les variables 261 à 269 ; commande EFCT 29.
; ==============================================================================================
Gameflow_ClearFlags261_269_D1B1		proc far

arg_0		= word ptr  6

		push	bp
		mov	bp, sp
		mov	ax, [bp+arg_0]
		push	105h
		call	GameVar_Clear_A4F0
		pop	cx
		push	106h
		call	GameVar_Clear_A4F0
		pop	cx
		push	107h
		call	GameVar_Clear_A4F0
		pop	cx
		push	108h
		call	GameVar_Clear_A4F0
		pop	cx
		push	109h
		call	GameVar_Clear_A4F0
		pop	cx
		push	10Ah
		call	GameVar_Clear_A4F0
		pop	cx
		push	10Bh
		call	GameVar_Clear_A4F0
		pop	cx
		push	10Ch
		call	GameVar_Clear_A4F0
		pop	cx
		push	10Dh
		call	GameVar_Clear_A4F0
		pop	cx
		pop	bp
		retf
Gameflow_ClearFlags261_269_D1B1		endp

; ----------------------------------------------------------------------

; Attributes: bp-based frame

; ==============================================================================================
; far (partie) : conversation de remise de médaille après une mission, 0 sinon ; appelée par
; GOTO_NEXT_MISSION (Gameflow_RunEffect, loc_AC3A), qui lance alors
; Gameflow_PlayMidgame_6741E(4, conversation). Lit les victoires du joueur v = mot
; [partie+2AEh] (premier mot du bloc de 26 octets du pilote 0, rempli par
; Gameflow_ReadMisn2Op_67CD9 avec le chunk KILL). Tests dans l'ordre, le premier qui réussit
; pose sa variable (GameVar_SetFlag_A455) et rend la conversation : v >= 5, variable 261 nulle
; et variable 271 nulle : 207 ; v >= 10, 262, 271 nulle : 208 ; v >= 15, 263, 271 nulle : 209
; ; v >= 20, 264, 271 nulle : 210 ; v >= 30, variable 266 nulle : 212 (211 si la variable 271
; est posée) ; v >= 60, variable 270 nulle : 214 (213 si 271 posée) ; sinon 0 (xor ax, ax au
; début de seg023). analysis/wings/WOG_CINEMATIQUES.md § 3 ter.
; ==============================================================================================
Gameflow_MedalConversation_D20A		proc far

arg_0		= word ptr  6

		push	bp
		mov	bp, sp
		push	si
		mov	si, [bp+arg_0]
		mov	si, [si+2AEh]
		cmp	si, 5
		jl	short loc_D243
		push	105h
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D243
		push	10Fh
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D243
		push	105h
		call	GameVar_SetFlag_A455
		pop	cx
		mov	ax, 0CFh
		jmp	loc_D332

loc_D243:
		cmp	si, 0Ah
		jl	short loc_D271
		push	106h
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D271
		push	10Fh
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D271
		push	106h
		call	GameVar_SetFlag_A455
		pop	cx
		mov	ax, 0D0h
		jmp	loc_D332

loc_D271:
		cmp	si, 0Fh
		jl	short loc_D29F
		push	107h
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D29F
		push	10Fh
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D29F
		push	107h
		call	GameVar_SetFlag_A455
		pop	cx
		mov	ax, 0D1h
		jmp	loc_D332

loc_D29F:
		cmp	si, 14h
		jl	short loc_D2CC
		push	108h
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D2CC
		push	10Fh
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D2CC
		push	108h
		call	GameVar_SetFlag_A455
		pop	cx
		mov	ax, 0D2h
		jmp	short loc_D332

loc_D2CC:
		cmp	si, 1Eh
		jl	short loc_D2FE
		push	10Ah
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D2FE
		push	10Ah
		call	GameVar_SetFlag_A455
		pop	cx
		push	10Fh
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D2F9
		mov	ax, 0D4h
		jmp	short loc_D332

loc_D2F9:
		mov	ax, 0D3h
		jmp	short loc_D332

loc_D2FE:
		cmp	si, 3Ch
		jl	short loc_D330
		push	10Eh
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D330
		push	10Eh
		call	GameVar_SetFlag_A455
		pop	cx
		push	10Fh
		call	GameVar_Get_A40C
		pop	cx
		or	ax, ax
		jnz	short loc_D32B
		mov	ax, 0D6h
		jmp	short loc_D332

loc_D32B:
		mov	ax, 0D5h
		jmp	short loc_D332
Gameflow_MedalConversation_D20A		endp
seg022		ends
