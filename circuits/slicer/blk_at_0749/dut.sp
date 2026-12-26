* Adapted from Analog Circuits SKY130. analogtobi_0749, core. See docs/blocks.md.
.subckt blk_at_0749 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
C1 n8 n7 1p
C2 vout1 vss 1p
${prefix}3 n7 vcont2 vin1 vss ${nmos} ${width}
${prefix}4 vout1 vcont3 n8 vss ${nmos} ${width}
${prefix}5 vout1 n8 vss vss ${nmos} ${width}
${prefix}6 n7 vcont1 vss vss ${nmos} ${width}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_0749
