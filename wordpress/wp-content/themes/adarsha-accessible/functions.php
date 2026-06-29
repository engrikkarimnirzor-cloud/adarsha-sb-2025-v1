<?php
/**
 * Adarsha Accessible theme setup.
 *
 * @package Adarsha_Accessible
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

add_action( 'wp_enqueue_scripts', 'adarsha_accessible_enqueue_styles' );
/**
 * Enqueue parent and child theme styles.
 */
function adarsha_accessible_enqueue_styles() {
	wp_enqueue_style( 'twentytwentyfour-style', get_template_directory_uri() . '/style.css', array(), wp_get_theme( 'twentytwentyfour' )->get( 'Version' ) );
	wp_enqueue_style( 'adarsha-accessible-style', get_stylesheet_uri(), array( 'twentytwentyfour-style' ), wp_get_theme()->get( 'Version' ) );
}

add_action( 'after_setup_theme', 'adarsha_accessible_setup' );
/**
 * Register navigation areas used by the school site.
 */
function adarsha_accessible_setup() {
	register_nav_menus(
		array(
			'primary' => __( 'Main menu', 'adarsha-accessible' ),
			'footer'  => __( 'Footer menu', 'adarsha-accessible' ),
		)
	);
}
