/*
 * Copyright (c) 2002-2026, City of Paris
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 *
 *  1. Redistributions of source code must retain the above copyright notice
 *     and the following disclaimer.
 *
 *  2. Redistributions in binary form must reproduce the above copyright notice
 *     and the following disclaimer in the documentation and/or other materials
 *     provided with the distribution.
 *
 *  3. Neither the name of 'Mairie de Paris' nor 'Lutece' nor the names of its
 *     contributors may be used to endorse or promote products derived from
 *     this software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
 * ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS OR CONTRIBUTORS BE
 * LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 *
 * License 1.0
 */
package fr.paris.lutece.plugins.workflow.modules.formsautomaticassignment.service;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

import fr.paris.lutece.test.LuteceTestCase;
import fr.paris.lutece.test.mocks.MockHttpServletRequest;

/**
 * The link to the form response in the notification of the automatic assignment
 */
public class AutomaticAssignmentRecapUrlTest extends LuteceTestCase
{
    private static final String FRONT_URL = "https://front.example.test/site";
    private static final String ADMIN_URL = "https://admin.example.test/site";

    private static MockHttpServletRequest request( String strHost, String strServletPath )
    {
        MockHttpServletRequest request = new MockHttpServletRequest( );
        request.addHeader( "Host", strHost );
        request.setServletPath( strServletPath );

        return request;
    }

    @AfterEach
    public void clearUrls( )
    {
        System.clearProperty( "lutece.prod.url" );
        System.clearProperty( "lutece.admin.prod.url" );
    }

    /**
     * A back office with its own host: an action of the front office gives a link to the back office
     */
    @Test
    public void testLinkLeadsToTheBackOffice( )
    {
        System.setProperty( "lutece.prod.url", FRONT_URL );
        System.setProperty( "lutece.admin.prod.url", ADMIN_URL );

        String strUrl = AutomaticAssignmentService.getRecapUrl( request( "front.example.test", "/jsp/site/Portal.jsp" ), 3, 12 );
        assertTrue( strUrl.startsWith( ADMIN_URL + "/jsp/admin/plugins/forms/" ), strUrl );
        assertTrue( strUrl.endsWith( "&filter_forms_id_form=3&id_form_response=12" ), strUrl );
        assertEquals( strUrl, AutomaticAssignmentService.getRecapUrl( null, 3, 12 ) );
    }

    /**
     * Without property, an action of the back office keeps the url of its request
     */
    @Test
    public void testLinkWithoutProperty( )
    {
        String strUrl = AutomaticAssignmentService.getRecapUrl( request( "admin.example.test", "/jsp/admin/workflow.jsp" ), 3, 12 );
        assertTrue( strUrl.startsWith( "http://admin.example.test" ), strUrl );
    }
}
