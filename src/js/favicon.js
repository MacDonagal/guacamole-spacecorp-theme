/*
 * SpaceCorp // favicon
 * Remplace l'icône par défaut de Guacamole par l'emblème SpaceCorp.
 * Pendant une session, Guacamole continue d'afficher la miniature de
 * l'écran distant ; il revient à l'emblème en quittant la connexion.
 */
angular.module('index').config(['$provide', function spacecorpFavicon($provide) {

    $provide.decorator('iconService', ['$delegate', function decorateIconService($delegate) {

        var BASE = 'app/ext/homelab-theme/images/';

        var applyIcons = function applyIcons() {
            $('link[rel=icon]').each(function () {
                var large = this.getAttribute('sizes') === '144x144';
                this.setAttribute('href', BASE + (large ? 'favicon-144.png' : 'favicon-64.png'));
            });
            $('link[rel=apple-touch-icon]').attr('href', BASE + 'favicon-180.png');
        };

        $delegate.setDefaultIcons = applyIcons;
        applyIcons();

        return $delegate;

    }]);

}]);

// Force l'instanciation du service au démarrage (avant toute navigation)
angular.module('index').run(['iconService', function initSpacecorpFavicon(iconService) {
    iconService.setDefaultIcons();
}]);
