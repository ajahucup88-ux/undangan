/* Konfigurasi build CSS (menggantikan tailwind.config di dalam index.html). */
module.exports = {
    content: ['./index.html', './admin.html'],
    theme: {
        extend: {
            fontFamily: {
                serif: ['"Playfair Display"', 'serif'],
                script: ['"Cormorant Garamond"', 'serif'],
                sans: ['"Poppins"', 'sans-serif'],
            },
            colors: {
                pastel: {
                    cream: '#F5F7F4', sand: '#DCE6DD', sage: '#657A69', sageLight: '#E4ECE6',
                    rose: '#819787', roseLight: '#ECF2ED', gold: '#D4AF62', goldLight: '#F3ECCF',
                    charcoal: '#263C2E', muted: '#667369'
                }
            },
            boxShadow: {
                soft: '0 30px 60px -20px rgba(38, 60, 46, 0.28)',
                card: '0 14px 34px -8px rgba(212, 175, 98, 0.18)',
                nav: '0 -10px 25px -5px rgba(0,0,0,0.05)'
            }
        }
    }
};
