* Analog Circuits SKY130, analogtobi_1100. See docs/source-audit.md.
.subckt port_at_1100 vb1 vb2 vcont1 vdd vin1 vout1 vss
${prefix}1 n9 n8 vss vss ${nmos} ${width}
${prefix}2 n8 vin1 vss vss ${nmos} ${width}
R3 vout1 vss 10k
R4 vb1 vin1 10k
L5 vss wireL5 5n
RL5 wireL5 vout1 1
L6 n11 wireL6 5n
RL6 wireL6 n12 1
L7 n10 wireL7 5n
RL7 wireL7 n11 1
L8 n9 wireL8 5n
RL8 wireL8 n10 1
L9 n9 wireL9 5n
RL9 wireL9 vdd 1
L10 n8 wireL10 5n
RL10 wireL10 vb2 1
L11 vb2 wireL11 5n
RL11 wireL11 n7 1
L12 n7 wireL12 5n
RL12 wireL12 n8 1
C13 vout1 vss 1p
C14 vout1 n12 1p
C15 n12 vss 1p
C16 n11 vss 1p
C17 n10 vss 1p
C18 vb2 n7 1p
C19 n7 n8 1p
${prefix}20 n9 vcont1 vdd vdd ${pmos} ${mir}
.ends port_at_1100
